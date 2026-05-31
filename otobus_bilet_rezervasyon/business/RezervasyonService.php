<?php
require_once __DIR__ . "/../dal/RezervasyonDAL.php";
class RezervasyonService {
    private $dal;
    public function __construct(){ $this->dal = new RezervasyonDAL(); }
    public function listele(){ return $this->dal->listele(); }
    public function hizliOlustur($params){ return $this->dal->hizliOlustur($params); }
    public function ekle($params){ return $this->dal->ekle($params); }
    public function guncelle($params){ return $this->dal->guncelle($params); }
    public function sil($id){ return $this->dal->sil($id); }
}
?>
