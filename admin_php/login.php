<?php
require __DIR__.'/lib.php';
if(token()){header('Location: index.php');exit;}
$error='';
if($_SERVER['REQUEST_METHOD']==='POST'){
 checkCsrf();
 $email=trim((string)($_POST['email']??''));$password=(string)($_POST['password']??'');
 $res=api('POST','/auth/login',['email'=>$email,'password'=>$password,'client'=>'admin'],false);
 if($res['ok']&&($res['body']['user']['role']??null)==='admin'&&isset($res['body']['token'])){
  session_regenerate_id(true);$_SESSION['admin_token']=$res['body']['token'];
  $_SESSION['admin_name']=$res['body']['user']['name']??'Admin';
  header('Location: index.php');exit;
 }
 $error=$res['body']['message']??'Login gagal. Pastikan akun admin dibuat melalui php artisan scholarify:admin.';
}
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Masuk Admin — Scholarify</title><link rel="stylesheet" href="assets/style.css"></head><body class="loginbody"><main class="loginbox">
<div class="brand">✦ Scholarify<span>.</span></div><p class="muted">Control Center · PHP Native + Laravel API</p>
<h1>Selamat datang kembali</h1><p class="muted">Masuk dengan akun admin yang dibuat dari CLI Laravel.</p>
<?php if($error):?><div class="error"><?=e($error)?></div><?php endif;?>
<form method="post"><?=csrfInput()?><label>Email admin<input required type="email" name="email" autocomplete="username" placeholder="admin@contoh.com"></label>
<label>Password<input required type="password" name="password" autocomplete="current-password"></label>
<button class="primary">Masuk ke Dashboard</button></form>
<p class="muted small">Akun pengguna biasa tidak dapat masuk ke halaman ini.</p></main></body></html>
