<?php
$loc = strstr($_SERVER["REQUEST_URI"],"/");
header("location:$loc");