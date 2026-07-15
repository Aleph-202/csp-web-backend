<?php
include('inc/include.php');
include("geoip.inc");



$gi = geoip_open("GeoIP.dat",GEOIP_STANDARD);
$country = geoip_country_code_by_addr($gi, $_SERVER['REMOTE_ADDR']);
geoip_close($gi);
$ip = tryget("ip");
if(!$ip) $ip = $_SERVER["REMOTE_ADDR"];
echo $ip;	
$device= tryget('device');
if(tryget('android'))
	$device = 'android';
elseif(tryget('IPhonePlayer'))
	$device = 'IPhonePlayer';

$referer=tryget('referer',100);



//if(mysql_query("INSERT INTO `clickcount` (`userCount`, `date`) VALUES ('0', CURDATE()) ON DUPLICATE Key Update userCount =userCount +1"))
//	echo("Insterted\r\n");

//if(mysql_query("INSERT INTO usercount (`ip`, `dt`,device,country) VALUES ('$ip', CURDATE(),'$device','$country')"))
//	echo("Insterted1\r\n");
mysql_query("INSERT INTO usercount2 (`ip`, device,country) VALUES ('$ip', '$device','$country') on DUPLICATE key update count=count+1") or trigger_error();

//if(mysql_query("insert into iplastlogin (ip,date,device,country) values('$ip',CURDATE(),'$device','$country') on DUPLICATE key update date=CURDATE(), device='$device', country='$country'"))
//	echo("Insterted3");

//if(mysql_query("insert into newusers2 (ip,date,device,country) values('$ip',CURDATE(),'$device','$country')"))
//	echo("Insterted4");


if($referer)
{	
	$url= $referer;
	$host = parse_url($url, PHP_URL_HOST);
	$host = array_reverse(explode('.', $host));
	$host = $host[1].'.'.$host[0];
	
	mysql_query("insert into referers (referer) values('$host') ON DUPLICATE Key Update count =count +1 ") or trigger_error("Referer");
}

//file_put_contents("count.txt","1", FILE_APPEND);

compare('count');
compare("device:$device");