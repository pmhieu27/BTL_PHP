<?php
/**
 * Comprehensive System Audit - Check tất cả các vấn đề
 */
header('Content-Type: text/html; charset=utf-8');
?>
<!DOCTYPE html>
<html>
<head>
    <title>System Audit Report</title>
    <style>
        body { font-family: monospace; padding: 20px; background: #f5f5f5; }
        .section { background: white; margin: 20px 0; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .pass { color: green; } .fail { color: red; } .warn { color: orange; }
        .code { background: #f0f0f0; padding: 10px; border-radius: 4px; overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; }
        th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
        th { background: #f9f9f9; }
    </style>
</head>
<body>

<h1>🔍 System Comprehensive Audit</h1>

<?php
require_once __DIR__ . '/api/config.php';

// ============ 1. CHECK FILE PATHS ============
echo "<div class='section'>";
echo "<h2>1️⃣ File Paths Check</h2>";
$critical_files = [
    'api/auth/login.php' => 'Login API',
    'api/auth.php' => 'Auth Helper',
    'api/config.php' => 'Config',
    'db/generate_test_accounts.php' => 'Generate Accounts',
    'auth/login.html' => 'Login Page',
];

echo "<table><tr><th>File</th><th>Description</th><th>Status</th></tr>";
foreach ($critical_files as $file => $desc) {
    $path = __DIR__ . '/' . $file;
    $exists = file_exists($path);
    $status = $exists ? '<span class="pass">✅ EXISTS</span>' : '<span class="fail">❌ MISSING</span>';
    echo "<tr><td>$file</td><td>$desc</td><td>$status</td></tr>";
}
echo "</table>";
echo "</div>";

// ============ 2. CHECK DATABASE ============
echo "<div class='section'>";
echo "<h2>2️⃣ Database Check</h2>";
try {
    $test = $conn->query("SELECT 1");
    echo "<p class='pass'>✅ Database connected</p>";
    
    // Check users table
    $result = $conn->query("SHOW COLUMNS FROM users")->fetchAll(PDO::FETCH_ASSOC);
    echo "<h3>Users Table Columns:</h3>";
    echo "<table><tr><th>Column</th><th>Type</th></tr>";
    foreach ($result as $row) {
        echo "<tr><td>{$row['Field']}</td><td>{$row['Type']}</td></tr>";
    }
    echo "</table>";
} catch (Exception $e) {
    echo "<p class='fail'>❌ DB Error: " . $e->getMessage() . "</p>";
}
echo "</div>";

// ============ 3. CHECK TEST ACCOUNTS ============
echo "<div class='section'>";
echo "<h2>3️⃣ Test Accounts Check</h2>";
try {
    $accounts = $conn->query("SELECT id, email, role, password_hash, password FROM users WHERE email LIKE '%@meal.com' ORDER BY role")->fetchAll(PDO::FETCH_ASSOC);
    
    if (count($accounts) === 0) {
        echo "<p class='fail'>❌ NO TEST ACCOUNTS FOUND</p>";
        echo "<p>Run: <a href='db/generate_test_accounts.php' target='_blank'>Generate Test Accounts</a></p>";
    } else {
        echo "<p class='pass'>✅ Found " . count($accounts) . " test accounts</p>";
        echo "<table>";
        echo "<tr><th>Email</th><th>Role</th><th>Hash Status</th><th>Bcrypt Valid?</th></tr>";
        foreach ($accounts as $acc) {
            $hash = $acc['password_hash'] ?? $acc['password'] ?? '';
            $bcrypt_ok = (strpos($hash, '$2y$') === 0) ? '<span class="pass">✅ Yes</span>' : '<span class="fail">❌ No</span>';
            $hash_display = strlen($hash) > 30 ? substr($hash, 0, 30) . '...' : $hash;
            echo "<tr>";
            echo "<td>{$acc['email']}</td>";
            echo "<td>{$acc['role']}</td>";
            echo "<td><code>$hash_display</code></td>";
            echo "<td>$bcrypt_ok</td>";
            echo "</tr>";
        }
        echo "</table>";
    }
} catch (Exception $e) {
    echo "<p class='fail'>❌ Error: " . $e->getMessage() . "</p>";
}
echo "</div>";

// ============ 4. TEST PASSWORD VERIFICATION ============
echo "<div class='section'>";
echo "<h2>4️⃣ Password Verification Test</h2>";
try {
    // Test each account type
    $test_cases = [
        ['email' => 'admin1@meal.com', 'pwd' => 'Admin@123'],
        ['email' => 'kitchen1@meal.com', 'pwd' => 'Kitchen@123'],
        ['email' => 'emp1@meal.com', 'pwd' => 'Employee@123'],
    ];
    
    echo "<table>";
    echo "<tr><th>Email</th><th>Password</th><th>Verify Result</th><th>Status</th></tr>";
    
    foreach ($test_cases as $test) {
        $stmt = $conn->prepare("SELECT COALESCE(password_hash, password) as pwd FROM users WHERE email = ?");
        $stmt->execute([$test['email']]);
        $user = $stmt->fetch();
        
        if (!$user) {
            echo "<tr><td>{$test['email']}</td><td>-</td><td>-</td><td><span class='fail'>Account not found</span></td></tr>";
            continue;
        }
        
        $result = password_verify($test['pwd'], $user['pwd']);
        $status = $result ? '<span class="pass">✅ PASS</span>' : '<span class="fail">❌ FAIL</span>';
        echo "<tr><td>{$test['email']}</td><td>{$test['pwd']}</td><td>" . ($result ? 'Match' : 'No Match') . "</td><td>$status</td></tr>";
    }
    echo "</table>";
} catch (Exception $e) {
    echo "<p class='fail'>❌ Error: " . $e->getMessage() . "</p>";
}
echo "</div>";

// ============ 5. CHECK LOGIN.PHP ============
echo "<div class='section'>";
echo "<h2>5️⃣ Check login.php File</h2>";
$login_php = file_get_contents(__DIR__ . '/api/auth/login.php');
echo "<p>File size: " . strlen($login_php) . " bytes</p>";

$checks = [
    'password_verify' => 'Password verification check',
    'COALESCE(password_hash' => 'Password column handling',
    'json_error' => 'Error handling',
    'session_regenerate_id' => 'Session security',
];

echo "<table><tr><th>Check</th><th>Found?</th></tr>";
foreach ($checks as $search => $desc) {
    $found = strpos($login_php, $search) !== false;
    $status = $found ? '<span class="pass">✅</span>' : '<span class="fail">❌</span>';
    echo "<tr><td>$desc ($search)</td><td>$status</td></tr>";
}
echo "</table>";
echo "</div>";

// ============ 6. CHECK AUTH.PHP ============
echo "<div class='section'>";
echo "<h2>6️⃣ Check auth.php File</h2>";
$auth_php = file_get_contents(__DIR__ . '/api/auth.php');
echo "<p>File size: " . strlen($auth_php) . " bytes</p>";

$checks = [
    'normalize_role' => 'Role normalization',
    'require_role' => 'Role checking',
    'ensure_employee_profile_exists' => 'Employee profile creation',
];

echo "<table><tr><th>Function</th><th>Found?</th></tr>";
foreach ($checks as $search => $desc) {
    $found = strpos($auth_php, $search) !== false;
    $status = $found ? '<span class="pass">✅</span>' : '<span class="fail">❌</span>';
    echo "<tr><td>$desc</td><td>$status</td></tr>";
}
echo "</table>";
echo "</div>";

// ============ 7. SIMULATE LOGIN ============
echo "<div class='section'>";
echo "<h2>7️⃣ Simulate Login Process</h2>";
try {
    // Simulate logging in as kitchen staff
    $test_email = 'kitchen1@meal.com';
    $test_password = 'Kitchen@123';
    
    echo "<p>Simulating login for: <strong>$test_email</strong></p>";
    
    // Step 1: Get user
    $stmt = $conn->prepare("SELECT id, COALESCE(password_hash, password) AS password, role FROM users WHERE email = ? LIMIT 1");
    $stmt->execute([$test_email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$user) {
        echo "<p class='fail'>❌ Step 1: User not found</p>";
    } else {
        echo "<p class='pass'>✅ Step 1: User found (ID: {$user['id']}, Role: {$user['role']})</p>";
        
        // Step 2: Verify password
        $pwd_ok = password_verify($test_password, $user['password']);
        if (!$pwd_ok) {
            echo "<p class='fail'>❌ Step 2: Password verification failed</p>";
            echo "<p>Hash: " . substr($user['password'], 0, 50) . "...</p>";
        } else {
            echo "<p class='pass'>✅ Step 2: Password verified</p>";
            
            // Step 3: Check role normalization
            echo "<p>Role from DB: <strong>{$user['role']}</strong></p>";
            echo "<p class='pass'>✅ Step 3: Should redirect to <strong>kitchen_staff_dashboard.html</strong></p>";
        }
    }
} catch (Exception $e) {
    echo "<p class='fail'>❌ Simulation error: " . $e->getMessage() . "</p>";
}
echo "</div>";

// ============ 8. SUMMARY ============
echo "<div class='section' style='background: #ffe6e6;'>";
echo "<h2>📋 SUMMARY & FIXES</h2>";
echo "<ol>";
echo "<li>If test accounts not found: Run <a href='db/generate_test_accounts.php' target='_blank'>Generate Test Accounts</a></li>";
echo "<li>If password verification fails: Delete and regenerate accounts</li>";
echo "<li>If login still fails: Check browser console for errors</li>";
echo "<li>After login, you should be redirected to kitchen_staff_dashboard.html</li>";
echo "</ol>";
echo "</div>";

?>

</body>
</html>
