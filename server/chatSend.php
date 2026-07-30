<?php
include('inc/include.php');

$name = get("name", 12);
$msg = get("msg", 500);
$version = tryget("version", 10, "0");
$source = tryget("source", 12, "");


$rs = mysql_query("SELECT name FROM chat_bans WHERE name='$name' LIMIT 1");
if ($rs && mysql_num_rows($rs)) {
    die("You are banned from chat");
}


$rs = mysql_query("SELECT msgID FROM csmh WHERE name='$name' AND banned=0 LIMIT 1");
if ($rs && mysql_num_rows($rs)) {
    die("You are banned from chat");
}


$ip = tryget("ip", 45, $_SERVER['REMOTE_ADDR']);
$date = date('Y-m-d');
$datetime = date('Y-m-d H:i:s');

mysql_query("
    INSERT INTO csmh (name, ip, banned, msg, version, createTime, updateTime, source, cnt) 
    VALUES ('$name', '$ip', 1, '$msg', '$version', '$date', '$datetime', '$source', 0)
") or trigger_error("chatSend error");


$msgID = mysql_insert_id();
$udpMsg = str_replace(array('|', "\r", "\n"), array('&#124;', '', ''), $msg);
$udpMessage = "$msgID|$name|$udpMsg|$version|$datetime|$source";
print3($udpMessage);


echo $msgID;
