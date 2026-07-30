<?php
include('inc/include.php');

$limit = tryget("limit", 10, 50);
$lastMsgID = tryget("lastID", 20, "0");
$source = tryget("source", 12, "");

$sourceCondition = ($source !== "") ? "AND source = '" . mysql_real_escape_string($source) . "'" : "";

$rs = mysql_query("
    SELECT msgID, name, msg, version, updateTime, source
    FROM csmh 
    WHERE banned = 1 AND msgID > $lastMsgID $sourceCondition
    ORDER BY msgID ASC 
    LIMIT $limit
") or trigger_error("chatGet error");

$messages = array();
while ($row = mysql_fetch_array($rs, MYSQL_ASSOC)) {
    $messages[] = $row;
}


$output = array();
foreach ($messages as $m) {
    $output[] = "{$m['msgID']}|{$m['name']}|{$m['msg']}|{$m['version']}|{$m['updateTime']}|{$m['source']}";
}
echo implode("\n", $output);