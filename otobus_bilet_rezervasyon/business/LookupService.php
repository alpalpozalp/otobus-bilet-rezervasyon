<?php
require_once __DIR__ . "/../dal/LookupDAL.php";
class LookupService {
    private $dal;
    public function __construct(){ $this->dal = new LookupDAL(); }
    public function kullanicilar(){ return $this->dal->kullanicilar(); }
    public function yolcular(){ return $this->dal->yolcular(); }
    public function sehirler(){ return $this->dal->sehirler(); }
    public function otobusler(){ return $this->dal->otobusler(); }
    public function koltuklar(){ return $this->dal->koltuklar(); }
    public function bosKoltuklar($sefer_id){ return $this->dal->bosKoltuklar($sefer_id); }
    public function seferler(){ return $this->dal->seferler(); }
    public function rezervasyonlar(){ return $this->dal->rezervasyonlar(); }
}
?>
