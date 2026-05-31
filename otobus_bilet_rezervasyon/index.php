<?php include 'header.php'; ?>
<div class="panel">
    <h1>Otobüs Bileti Rezervasyon Sistemi</h1>
    <p class="muted">Bu uygulamada önce güzergah seçilir, uygun seferler listelenir ve boş koltuk durumuna göre rezervasyon oluşturulur.</p>
</div>
<div class="grid4">
    <a class="home-card" href="seferler.php"><h2>Sefer Ara</h2><p>Kalkış ve varış şehrine göre seferleri gör.</p></a>
    <a class="home-card" href="rezervasyonlar.php"><h2>Rezervasyonlar</h2><p>Oluşturulan rezervasyonları listele.</p></a>
    <a class="home-card" href="biletler.php"><h2>Biletler</h2><p>Kesilen bilet kayıtlarını görüntüle.</p></a>
    <a class="home-card" href="odemeler.php"><h2>Ödemeler</h2><p>Rezervasyon ödemelerini takip et.</p></a>
</div>
<div class="panel">
    <h2>Sistemin İşleyişi</h2>
    <div class="steps">
        <div class="step"><b>1. Sefer seçilir</b><span class="small">Güzergah, tarih ve fiyat görülür.</span></div>
        <div class="step"><b>2. Koltuk durumu</b><span class="small">Dolu ve boş koltuk sayısı görüntülenir.</span></div>
        <div class="step"><b>3. Bilgiler girilir</b><span class="small">Yolcu bilgileriyle rezervasyon açılır.</span></div>
        <div class="step"><b>4. Ödeme yapılır</b><span class="small">Ödeme başarılıysa rezervasyon onaylanır.</span></div>
    </div>
</div>
<?php include 'footer.php'; ?>
