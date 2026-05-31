<?php
require_once __DIR__ . "/../config/Database.php";
class BaseDAL {
    protected $conn;
    public function __construct() { $db = new Database(); $this->conn = $db->baglan(); }
    protected function listeleProc($proc) {
        $stmt = $this->conn->prepare("CALL $proc()");
        $stmt->execute(); $data = $stmt->fetchAll(PDO::FETCH_ASSOC); $stmt->closeCursor(); return $data;
    }
    protected function getirProc($proc, $params = []) {
        $q = implode(',', array_fill(0, count($params), '?'));
        $sql = count($params) > 0 ? "CALL $proc($q)" : "CALL $proc()";
        $stmt = $this->conn->prepare($sql);
        $stmt->execute(array_values($params));
        $data = $stmt->fetchAll(PDO::FETCH_ASSOC); $stmt->closeCursor(); return $data;
    }
    protected function calistirProc($proc, $params = []) {
        $q = implode(',', array_fill(0, count($params), '?'));
        $sql = count($params) > 0 ? "CALL $proc($q)" : "CALL $proc()";
        $stmt = $this->conn->prepare($sql);
        $ok = $stmt->execute(array_values($params)); $stmt->closeCursor(); return $ok;
    }
}
?>
