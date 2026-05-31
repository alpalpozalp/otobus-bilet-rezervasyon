<?php
require_once __DIR__ . "/business/BiletService.php";

$srv = new BiletService();
$mesaj = "";

try {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['islem']) && $_POST['islem'] === 'sil') {
        $srv->sil($_POST['bilet_id']);
        $mesaj = 'Bilet silindi.';
    }
} catch (Exception $e) {
    $mesaj = 'İşlem hatası: ' . $e->getMessage();
}

$list = $srv->listele();
include 'header.php';
?>

<h1>Bilet Yönetimi</h1>
<?php if($mesaj) echo '<div class="message">'.htmlspecialchars($mesaj).'</div>'; ?>

<div class="panel">
    <h2>Bilet Listesi</h2>
    <p class="muted">Bu sayfada sistemde oluşturulan bilet kayıtları görüntülenir. Yeni bilet oluşturmak için Seferler sayfasından uygun sefer seçilerek rezervasyon yapılmalıdır.</p>

    <table>
        <tr>
            <th>ID</th>
            <th>Bilet No</th>
            <th>Sefer</th>
            <th>Yolcu</th>
            <th>Koltuk</th>
            <th>Fiyat</th>
            <th>Durum</th>
            <th>İşlem</th>
        </tr>
        <?php foreach($list as $b): ?>
        <tr>
            <td><?=$b['bilet_id']?></td>
            <td><?=htmlspecialchars($b['bilet_no'])?></td>
            <td><?=htmlspecialchars($b['kalkis_sehri'].' → '.$b['varis_sehri'])?></td>
            <td><?=htmlspecialchars($b['yolcu'])?></td>
            <td><?=htmlspecialchars($b['koltuk_no'])?></td>
            <td><?=$b['bilet_fiyati']?> TL</td>
            <td><?=htmlspecialchars($b['durum'])?></td>
            <td>
                <form method="post" onsubmit="return confirm('Bilet silinsin mi?');">
                    <input type="hidden" name="islem" value="sil">
                    <input type="hidden" name="bilet_id" value="<?=$b['bilet_id']?>">
                    <button class="danger">Sil</button>
                </form>
            </td>
        </tr>
        <?php endforeach; ?>
    </table>
</div>

<?php include 'footer.php'; ?>
