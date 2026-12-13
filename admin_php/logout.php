<?php
require __DIR__.'/lib.php';
if($_SERVER['REQUEST_METHOD']!=='POST'){http_response_code(405);exit;}
checkCsrf();
if(token())api('POST','/auth/logout');
$_SESSION=[];session_regenerate_id(true);
header('Location: login.php');exit;
