# Aplica chroma-key em todas as gerações a partir dos brutos.
$ErrorActionPreference = 'Stop'
$raw = 'C:\devel\games\crazy-carpet\generated_images'
$art = 'C:\devel\games\crazy-carpet\game\assets\art'
$ck = 'C:\Users\User\AppData\LocalLow\muse-shell-sandbox-01a2c1f3-e908-7e53-96a7-dc0185d37bbf\cc-skill\chroma-key.ps1'
$pairs = @(
    @('call_01a2c20c5ee775c99e6b711de5990e9b.png', 'hero.png'),
    @('call_01a2c20cc16a71e58b3d435f2b61ecd8.png', 'enemy_vulture.png'),
    @('call_01a2c20d28fb73e2b783e9fe38c770b8.png', 'enemy_scarab.png'),
    @('call_01a2c20d94e475d8b0f6f89c91c76b76.png', 'enemy_genie.png'),
    @('call_01a2c20dff4671c1a3a9b139e4cf3eb8.png', 'enemy_parrot.png'),
    @('call_01a2c20e6f997492b85d24d8fde7289c.png', 'enemy_automaton.png'),
    @('call_01a2c20ef5d1745596ced317191024d8.jpg', 'boss_witch.png'),
    @('call_01a2c20f7386740d9d2edeb01e1f917e.jpg', 'boss_snake.png'),
    @('call_01a2c20fe75a769baa029c849efcadd2.png', 'boss_skull.png'),
    @('call_01a2c210f726714c92a4cd364db84982.png', 'boss_lips.png'),
    @('call_01a2c211562f7375b33539941c343349.png', 'pickup_p.png'),
    @('call_01a2c21284cd735e809e072695fa4679.png', 'bg_f1_near.png'),
    @('call_01a2c21386a6728fade1af55a4a8188d.png', 'bg_f2_near.png'),
    @('call_01a2c2148d0d719d889cc422ed233916.png', 'bg_f3_near.png'),
    @('call_01a2c2159d0a7480bd72f3f93e69d24e.png', 'bg_f4_near.png')
)
foreach ($p in $pairs) {
    & $ck -In (Join-Path $raw $p[0]) -Out (Join-Path $art $p[1])
}
Write-Host 'CHROMA-ALL-OK'
