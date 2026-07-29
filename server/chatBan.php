<?php

include('inc/includeAcc.php'); 


$isMod = ($acc['mod'] == 1);

$action = tryget("action", 10, "");
$target = tryget("target", 12, "");
$reason = tryget("reason", 200, "No reason provided");
$duration = tryget("duration", 10, "0"); 

if (!$isMod) {
    die("Access denied. Moderators only.");
}

if (!$target) {
    die("Target player name required");
}

if ($action == "ban") {
    
    $now = date('Y-m-d H:i:s');
    $unbanTime = "NULL";
    if ($duration > 0) {
        $unbanTime = "'" . date('Y-m-d H:i:s', strtotime("+$duration hours")) . "'";
    }

    
    $rs = mysql_query("SELECT ip FROM csmh WHERE name='$target' ORDER BY updateTime DESC LIMIT 1");
    $targetIP = $_SERVER['REMOTE_ADDR'];
    if ($rs && mysql_num_rows($rs)) {
        $row = mysql_fetch_array($rs);
        $targetIP = $row['ip'];
    }

    mysql_query("
        INSERT INTO chat_bans (name, ip, banned_by, reason, ban_time, unban_time) 
        VALUES ('$target', '$targetIP', '$name', '$reason', '$now', $unbanTime)
        ON DUPLICATE KEY UPDATE 
            banned_by = '$name',
            reason = '$reason',
            ban_time = '$now',
            unban_time = $unbanTime
    ") or trigger_error("chatBan error");

    
    mysql_query("UPDATE csmh SET banned = 0 WHERE name = '$target'") or trigger_error("chatBan update error");

    
    print3("BAN|$target|$targetIP|$name|$reason|$now");

    echo "Player $target has been banned from chat";

} elseif ($action == "unban") {
    
    mysql_query("DELETE FROM chat_bans WHERE name = '$target'") or trigger_error("chatUnban error");
    mysql_query("UPDATE csmh SET banned = 1 WHERE name = '$target'") or trigger_error("chatUnban update error");

    
    print3("UNBAN|$target|$name|" . date('Y-m-d H:i:s'));

    echo "Player $target has been unbanned from chat";

} elseif ($action == "list") {
    
    $rs = mysql_query("SELECT name, ip, banned_by, reason, ban_time, unban_time FROM chat_bans ORDER BY ban_time DESC") or trigger_error("chatList error");

    echo "Banned players:\n";
    while ($row = mysql_fetch_array($rs, MYSQL_ASSOC)) {
        echo "{$row['name']}|{$row['ip']}|{$row['banned_by']}|{$row['reason']}|{$row['ban_time']}|{$row['unban_time']}\n";
    }

} else {
    die("Unknown action. Available: ban, unban, list");
}