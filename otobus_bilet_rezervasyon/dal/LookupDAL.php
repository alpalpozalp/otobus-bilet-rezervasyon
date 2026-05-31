<?php
require_once __DIR__ . "/BaseDAL.php";
class LookupDAL extends BaseDAL {
    public function kullanicilar(){ return $this->listeleProc('sp_Kullanici_Listele'); }
    public function yolcular(){ return $this->listeleProc('sp_Yolcu_Listele'); }
    public function sehirler(){ return $this->listeleProc('sp_Sehir_Listele'); }
    public function otobusler(){ return $this->listeleProc('sp_Otobus_Listele'); }
    public function koltuklar(){ return $this->listeleProc('sp_Koltuk_Listele'); }
    public function bosKoltuklar($sefer_id){ return $this->getirProc('sp_Bos_Koltuk_Listele', [$sefer_id]); }
    public function seferler(){ return $this->listeleProc('sp_Sefer_Listele'); }
    public function rezervasyonlar(){ return $this->listeleProc('sp_Rezervasyon_Listele'); }
}
?>
