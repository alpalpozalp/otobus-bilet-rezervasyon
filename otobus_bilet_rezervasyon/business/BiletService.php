<?php
require_once __DIR__ . "/../dal/BiletDAL.php";
class BiletService {
    private $dal;
    public function __construct(){ $this->dal = new BiletDAL(); }
    public function listele(){ return $this->dal->listele(); }
    public function ekle($params){ return $this->dal->ekle($params); }
    public function guncelle($params){ return $this->dal->guncelle($params); }
    public function sil($id){ return $this->dal->sil($id); }
}
?>
