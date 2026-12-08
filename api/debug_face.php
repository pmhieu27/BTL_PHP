<?php
// Temporary diagnostic - delete after debugging
header('Content-Type: application/json; charset=utf-8');
require_once 'config.php';
require_once 'auth.php';
require_role(['kitchen_staff', 'admin']);

const DBG_EMBED_DIM = 64;
const DBG_EMBED_MAX = 512;
const DBG_PREPROCESS_W = 320;
const DBG_PREPROCESS_H = 320;

function dbg_decode_data_url(string $dataUrl): ?string {
    if (!preg_match('/^data:image\/(png|jpeg|jpg);base64,/', $dataUrl)) return null;
    $b64 = preg_replace('/^data:image\/(png|jpeg|jpg);base64,/', '', $dataUrl);
    $bin = base64_decode($b64, true);
    return $bin !== false ? $bin : null;
}

function dbg_run_embedding(string $dataUrl): array {
    $binary = dbg_decode_data_url($dataUrl);
    if ($binary === null) return ['ok' => false, 'error' => 'bad data url'];

    $tmp = tempnam(sys_get_temp_dir(), 'dbg_') . '.jpg';
    if (@file_put_contents($tmp, $binary) === false) return ['ok' => false, 'error' => 'cannot write temp'];

    $script = dirname(__DIR__) . '/scripts/face_embedding_server.py';
    $py = '"c:/xampp/htdocs/QLBA/.venv/Scripts/python.exe"';
    $out = @shell_exec("$py " . escapeshellarg($script) . ' --image ' . escapeshellarg($tmp) . ' 2>&1');
    @unlink($tmp);

    if (!$out) return ['ok' => false, 'error' => 'python not responding'];
    // Extract JSON line (TF INFO lines pollute stdout with 2>&1)
    $jsonLine = null;
    foreach (array_reverse(explode("\n", $out)) as $line) {
        $line = trim($line);
        if ($line !== '' && $line[0] === '{') { $jsonLine = $line; break; }
    }
    if (!$jsonLine) return ['ok' => false, 'error' => 'no json in output: ' . substr($out, 0, 100)];
    $json = json_decode($jsonLine, true);
    if (!$json) return ['ok' => false, 'error' => 'bad python output: ' . substr($out, 0, 200)];
    if (($json['status'] ?? '') !== 'success') return ['ok' => false, 'error' => $json['message'] ?? 'unknown', 'raw' => $out];

    return ['ok' => true, 'embedding' => $json['embedding'], 'dim' => count($json['embedding'])];
}

function euclidean(array $a, array $b): float {
    $sum = 0.0;
    $len = min(count($a), count($b));
    for ($i = 0; $i < $len; $i++) { $d = $a[$i]-$b[$i]; $sum += $d*$d; }
    return sqrt($sum);
}

$input = json_decode(file_get_contents('php://input'), true);
$snapshot = trim($input['image'] ?? '');

if ($snapshot === '') {
    echo json_encode(['error' => 'send { "image": "<data_url>" }']);
    exit;
}

// Step 1: extract embedding from snapshot
$embedResult = dbg_run_embedding($snapshot);

// Step 2: load stored embeddings
$stored = [];
$stmt = $conn->query('SELECT ufd.user_id, s.full_name, ufd.face_encodings FROM user_face_data ufd LEFT JOIN students s ON s.user_id=ufd.user_id');
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    $encs = json_decode($row['face_encodings'], true);
    if (!is_array($encs)) continue;
    if (isset($encs[0]) && is_numeric($encs[0])) $encs = [$encs];
    $stored[] = ['user_id' => $row['user_id'], 'name' => $row['full_name'], 'encodings' => $encs, 'count' => count($encs)];
}

$result = [
    'snapshot_embedding' => $embedResult,
    'stored_users' => count($stored),
    'distances' => []
];

if ($embedResult['ok'] && !empty($stored)) {
    $incoming = array_map('floatval', $embedResult['embedding']);
    foreach ($stored as $u) {
        $minDist = null;
        foreach ($u['encodings'] as $enc) {
            if (!is_array($enc)) continue;
            $enc = array_map('floatval', $enc);
            $d = euclidean($incoming, $enc);
            if ($minDist === null || $d < $minDist) $minDist = $d;
        }
        $result['distances'][] = [
            'user_id' => $u['user_id'],
            'name' => $u['name'],
            'min_distance' => round($minDist ?? 999, 4),
            'stored_count' => $u['count'],
            'would_match_strict' => ($minDist !== null && $minDist <= 0.72),
            'would_match_fallback' => ($minDist !== null && $minDist <= 1.10),
        ];
    }
    usort($result['distances'], fn($a,$b) => $a['min_distance'] <=> $b['min_distance']);
    $result['best_match'] = $result['distances'][0] ?? null;
}

echo json_encode($result, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
