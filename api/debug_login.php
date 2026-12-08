<?php
/**
 * Debug login issues
 */
require_once __DIR__ . '/api/config.php';
require_once __DIR__ . '/api/auth.php';

echo "<h2>🔍 Login Debug Information</h2>";
echo "<hr>";

try {
    // 1. Check database connection
    echo "<h3>1️⃣ Database Connection</h3>";
    $test = $conn->query("SELECT 1")->fetch();
    echo "✅ Database connected<br>";
    
    // 2. Check users table structure
    echo "<h3>2️⃣ Users Table Columns</h3>";
    $columns = $conn->query("SHOW COLUMNS FROM users")->fetchAll(PDO::FETCH_ASSOC);
    echo "<table border='1' cellpadding='8'>";
    echo "<tr><th>Column</th><th>Type</th><th>Null</th><th>Key</th><th>Default</th></tr>";
    foreach ($columns as $col) {
        echo "<tr>";
        echo "<td>{$col['Field']}</td>";
        echo "<td>{$col['Type']}</td>";
        echo "<td>{$col['Null']}</td>";
        echo "<td>{$col['Key']}</td>";
        echo "<td>{$col['Default']}</td>";
        echo "</tr>";
    }
    echo "</table>";
    
    // 3. List all test accounts
    echo "<h3>3️⃣ Test Accounts in Database</h3>";
    $accounts = $conn->query("SELECT id, email, role, password_hash, password FROM users WHERE email LIKE '%@meal.com' ORDER BY role, email")->fetchAll(PDO::FETCH_ASSOC);
    
    if (empty($accounts)) {
        echo "❌ <strong>NO TEST ACCOUNTS FOUND!</strong><br>";
        echo "Run: <a href='db/generate_test_accounts.php'>db/generate_test_accounts.php</a>";
    } else {
        echo "✅ Found " . count($accounts) . " test accounts:<br>";
        echo "<table border='1' cellpadding='8'>";
        echo "<tr><th>ID</th><th>Email</th><th>Role</th><th>password_hash</th><th>password</th><th>Hash Looks Valid?</th></tr>";
        foreach ($accounts as $acc) {
            $ph = $acc['password_hash'] ?? '';
            $p = $acc['password'] ?? '';
            $hash = !empty($ph) ? $ph : $p;
            $valid = (strpos($hash, '$2y$') === 0) ? '✅ Yes' : '❌ No';
            echo "<tr>";
            echo "<td>{$acc['id']}</td>";
            echo "<td>{$acc['email']}</td>";
            echo "<td>{$acc['role']}</td>";
            echo "<td><code>" . (strlen($ph) > 30 ? substr($ph, 0, 30) . '...' : $ph) . "</code></td>";
            echo "<td><code>" . (strlen($p) > 30 ? substr($p, 0, 30) . '...' : $p) . "</code></td>";
            echo "<td>$valid</td>";
            echo "</tr>";
        }
        echo "</table>";
    }
    
    // 4. Test password verification
    echo "<h3>4️⃣ Password Verification Test</h3>";
    if (!empty($accounts)) {
        $testAccount = $accounts[0];
        $testPassword = 'Admin@123';
        if (strpos($testAccount['email'], 'admin') !== false) {
            $testPassword = 'Admin@123';
        } elseif (strpos($testAccount['email'], 'kitchen') !== false) {
            $testPassword = 'Kitchen@123';
        } else {
            $testPassword = 'Employee@123';
        }
        
        $hash = $testAccount['password_hash'] ?? $testAccount['password'];
        $result = password_verify($testPassword, $hash);
        echo "Test account: {$testAccount['email']}<br>";
        echo "Test password: $testPassword<br>";
        echo "Hash: <code>" . substr($hash, 0, 50) . "...</code><br>";
        echo "Verify result: " . ($result ? "✅ PASS" : "❌ FAIL") . "<br>";
    }
    
    // 5. Check if generate script exists
    echo "<h3>5️⃣ Setup Files</h3>";
    $files = [
        'db/generate_test_accounts.php' => 'Generate test accounts',
        'api/auth/login.php' => 'Login API',
        'api/auth.php' => 'Auth helpers'
    ];
    foreach ($files as $file => $desc) {
        $exists = file_exists(__DIR__ . '/' . $file);
        $status = $exists ? '✅' : '❌';
        echo "$status $file - $desc<br>";
    }
    
    // 6. Test full login flow
    echo "<h3>6️⃣ Full Login Flow Test</h3>";
    if (!empty($accounts)) {
        $testAccount = $accounts[0];
        $email = $testAccount['email'];
        
        // Determine password based on role
        $pwd = 'Employee@123';
        if ($testAccount['role'] === 'admin') $pwd = 'Admin@123';
        elseif ($testAccount['role'] === 'kitchen_staff') $pwd = 'Kitchen@123';
        
        // Get password hash from DB
        $stmt = $conn->prepare("SELECT COALESCE(password_hash, password) AS password FROM users WHERE email = ? LIMIT 1");
        $stmt->execute([$email]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
        
        if ($user) {
            $verified = password_verify($pwd, $user['password']);
            echo "Test email: $email<br>";
            echo "Test password: $pwd<br>";
            echo "Password verification: " . ($verified ? "✅ PASS" : "❌ FAIL") . "<br>";
            
            if (!$verified) {
                echo "<p style='color:red'><strong>⚠️ Password mismatch! Need to regenerate hashes.</strong></p>";
                echo "<a href='db/generate_test_accounts.php' style='background:red;color:white;padding:10px;text-decoration:none'>Run: Generate Test Accounts</a>";
            }
        }
    }
    
} catch (Exception $e) {
    echo "❌ Error: " . $e->getMessage();
    echo "<pre>" . $e->getTraceAsString() . "</pre>";
}
?>
