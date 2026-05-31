<?php
require_once __DIR__ . "/../dal/SeferDAL.php";
class SeferService {
    private $dal;
    public function __construct(){ $this->dal = new SeferDAL(); }
    public function listele(){ return $this->dal->listele(); }
    public function ara($kalkis, $varis){ return $this->dal->ara($kalkis, $varis); }
    public function detay($id){ return $this->dal->detay($id); }
    public function ekle($params){ return $this->dal->ekle($params); }
    public function guncelle($params){ return $this->dal->guncelle($params); }
    public function sil($id){ return $this->dal->sil($id); }
}
?>
