<?php

$name = get("name");
$passwordRaw = get("password");

$passwordMd5 = md5($passwordRaw);

$rs = mysql_query("
    SELECT * 
    FROM users 
    WHERE name='$name' 
      AND (password='$passwordMd5' OR password='$passwordRaw')
    LIMIT 1
");

if (!$rs || !mysql_num_rows($rs)) {
    die("Wrong login or password");
}

$acc = mysql_fetch_array($rs, MYSQL_ASSOC);

$password = $acc["password"];

?>