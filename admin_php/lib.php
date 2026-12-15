<?php
declare(strict_types=1);
ini_set('display_errors','0');
error_reporting(E_ALL);
// Keep session files outside the PHP admin document root.
$sessionDirectory=dirname(__DIR__).'/backend/storage/framework/admin-sessions';
if(!is_dir($sessionDirectory))mkdir($sessionDirectory,0700,true);
session_save_path($sessionDirectory);
session_name('scholarify_admin');
session_set_cookie_params(['lifetime'=>0,'path'=>'/','secure'=>!empty($_SERVER['HTTPS'])&&$_SERVER['HTTPS']!=='off',
 'httponly'=>true,'samesite'=>'Lax']);
session_start();
header('X-Content-Type-Options: nosniff');
header('X-Frame-Options: DENY');
header('Referrer-Policy: same-origin');
$configFile=__DIR__.'/config.php';
if(!file_exists($configFile)) {http_response_code(503);exit('Buat admin_php/config.php dari config.php.example dahulu.');}
$settings=require $configFile;
function e($v):string {return htmlspecialchars((string)($v??''),ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
function csrf():string {return $_SESSION['csrf']??=bin2hex(random_bytes(32));}
function csrfInput():string {return '<input type="hidden" name="csrf" value="'.e(csrf()).'">';}
function checkCsrf():void {if(!hash_equals(csrf(),(string)($_POST['csrf']??''))){http_response_code(419);exit('Token formulir kadaluarsa. Refresh dan ulangi.');}}
function token():?string {return $_SESSION['admin_token']??null;}
function mustLogin():void {if(!token()){header('Location: login.php');exit;}}
function api(string $method,string $path,?array $data=null,bool $authorized=true):array {
 global $settings;
 $base=rtrim($settings['api_base'],'/');
 if(!str_starts_with($path,'/'))return ['ok'=>false,'status'=>400,'body'=>['message'=>'Invalid path']];
 $h=curl_init($base.$path);
 if($h===false)return ['ok'=>false,'status'=>500,'body'=>['message'=>'cURL gagal diinisialisasi']];
 $headers=['Accept: application/json','Content-Type: application/json'];
 if($authorized&&token())$headers[]='Authorization: Bearer '.token();
 curl_setopt_array($h,[CURLOPT_RETURNTRANSFER=>true,CURLOPT_CUSTOMREQUEST=>$method,
  CURLOPT_HTTPHEADER=>$headers,CURLOPT_TIMEOUT=>15,CURLOPT_CONNECTTIMEOUT=>4]);
 if($data!==null)curl_setopt($h,CURLOPT_POSTFIELDS,json_encode($data));
 $res=curl_exec($h);$status=(int)curl_getinfo($h,CURLINFO_HTTP_CODE);
 if($res===false){$error=curl_error($h);curl_close($h);return ['ok'=>false,'status'=>0,'body'=>['message'=>'Laravel API tidak terhubung: '.$error]];}
 curl_close($h);$body=json_decode($res,true);
 if(!is_array($body))$body=['message'=>'Respons API bukan JSON'];
 return ['ok'=>$status>=200&&$status<300,'status'=>$status,'body'=>$body];
}
function flash(string $msg):void {$_SESSION['flash']=$msg;}
function redirectTo(string $page):void {header('Location: index.php?page='.rawurlencode($page));exit;}
function badge(string $status):string {return '<span class="badge status-'.e($status).'">'.e(str_replace('_',' ',strtoupper($status))).'</span>';}
function rupiah($v):string {return 'Rp'.number_format((float)$v,0,',','.');}
function apiForm(string $path,array $data):array {
 global $settings;
 $url=rtrim($settings['api_base'],'/').$path;
 if(!str_starts_with($path,'/'))return ['ok'=>false,'status'=>400,'body'=>['message'=>'Invalid path']];
 foreach(['poster','competition_banner','scholarship_banner','qris'] as $field){
  $files=$_FILES[$field]??null;
  if(!$files || $files['error']===UPLOAD_ERR_NO_FILE)continue;
  $limit=$field==='poster'?3145728:5242880;
  if($files['error']!==UPLOAD_ERR_OK||$files['size']>$limit||!is_uploaded_file($files['tmp_name']))return ['ok'=>false,'status'=>422,'body'=>['message'=>'Gambar terlalu besar atau gagal diunggah.']];
  $mime=(new finfo(FILEINFO_MIME_TYPE))->file($files['tmp_name']);
  if(!in_array($mime,['image/jpeg','image/png','image/webp'],true))return ['ok'=>false,'status'=>422,'body'=>['message'=>'Gunakan gambar PNG, JPG, atau WebP.']];
  $data[$field]=new CURLFile($files['tmp_name'],$mime,basename($files['name']));
 }
 $h=curl_init($url);
 curl_setopt_array($h,[CURLOPT_POST=>true,CURLOPT_RETURNTRANSFER=>true,CURLOPT_HTTPHEADER=>['Accept: application/json','Authorization: Bearer '.token()],CURLOPT_POSTFIELDS=>$data,CURLOPT_TIMEOUT=>25,CURLOPT_CONNECTTIMEOUT=>4]);
 $res=curl_exec($h);$status=(int)curl_getinfo($h,CURLINFO_HTTP_CODE);
 if($res===false){$error=curl_error($h);curl_close($h);return ['ok'=>false,'status'=>0,'body'=>['message'=>'API gagal: '.$error]];}
 curl_close($h);$body=json_decode($res,true);
 if(!is_array($body))$body=['message'=>'Respons API tidak valid'];
 return ['ok'=>$status>=200&&$status<300,'status'=>$status,'body'=>$body];
}
function selected($a,$b):string{return (string)$a===(string)$b?'selected':'';}
function field(array $row,string $key,string $placeholder='',string $type='text',bool $required=false):string {
 $v=(string)($row[$key]??'');
 return '<label>'.e($placeholder).'<input '.($required?'required ':'').'name="'.e($key).'" type="'.e($type).'" value="'.e($v).'" placeholder="'.e($placeholder).'"></label>';
}
function opportunityForm(string $kind,array $r=[],bool $editing=false):void {
 $isScholar=$kind==='scholarship';$type=$isScholar?'Beasiswa':'Lomba';
 ?>
 <form action="action.php" method="post" enctype="multipart/form-data" class="editor-form">
 <?=csrfInput()?><input type="hidden" name="action" value="<?=$kind?>_<?=$editing?'update':'create'?>">
 <?php if($editing):?><input type="hidden" name="id" value="<?=(int)$r['id']?>"><?php endif;?>
 <div class="form-grid">
 <?=field($r,'title','Nama '.$type,'text',true)?>
 <?=field($r,$isScholar?'provider':'organizer_name','Nama penyelenggara','text',true)?>
 <?php if(!$isScholar):?><?=field($r,'category','Kategori lomba','text',true)?><?php else:?><?=field($r,'level','Jenjang (S1/S2/S3)','text',true)?><?php endif;?>
 <label>Tingkat wilayah<select name="geographic_level"><?php foreach(['province'=>'Provinsi','national'=>'Nasional','international'=>'Internasional'] as $v=>$name):?><option value="<?=$v?>" <?=selected($r['geographic_level']??'national',$v)?>><?=$name?></option><?php endforeach;?></select></label>
 <label>Target peserta<select name="audience"><?php foreach(['pelajar'=>'Pelajar','mahasiswa'=>'Mahasiswa','umum'=>'Umum'] as $v=>$name):?><option value="<?=$v?>" <?=selected($r['audience']??'umum',$v)?>><?=$name?></option><?php endforeach;?></select></label>
 <label>Mode<select name="mode"><?php foreach(['online'=>'Online','offline'=>'Offline','hybrid'=>'Hybrid'] as $v=>$name):?><option value="<?=$v?>" <?=selected($r['mode']??'online',$v)?>><?=$name?></option><?php endforeach;?></select></label>
 <label>Biaya pendaftaran peserta<select name="participation_fee" data-fee-select><?php foreach(['free'=>'Gratis','paid'=>'Berbayar'] as $v=>$name):?><option value="<?=$v?>" <?=selected($r['participation_fee']??'free',$v)?>><?=$name?></option><?php endforeach;?></select></label>
 <?=field($r,'participant_fee_amount','HTM Peserta (Rp), jika berbayar','number')?>
 <?php if($isScholar):?><label>Wilayah beasiswa<select name="location_type"><option value="domestic" <?=selected($r['location_type']??'domestic','domestic')?>>Dalam Negeri</option><option value="international" <?=selected($r['location_type']??'domestic','international')?>>Luar Negeri</option></select></label>
 <?=field($r,'benefit','Manfaat beasiswa')?>
 <?php else:?><?=field($r,'prize','Hadiah / penghargaan')?><?php endif;?>
 <?=field($r,'deadline','Batas pendaftaran','date',true)?>
 <?php if(!$isScholar):?><?=field($r,'starts_at','Tanggal mulai (opsional)','date')?><?php endif;?>
 <label>Jenis formulir<select name="registration_mode"><option value="external" <?=selected($r['registration_mode']??'external','external')?>>Tautan eksternal</option><option value="internal" <?=selected($r['registration_mode']??'external','internal')?>>Formulir Scholarify</option></select></label>
 <?=field($r,'registration_url','Tautan pendaftaran (untuk formulir eksternal)','url')?>
 <?=field($r,'source_url','Link sumber resmi','url')?>
 <?=field($r,'poster_external_url','URL poster resmi (opsional)','url')?>
 <label>Unggah poster (JPG/PNG/WebP ≤3 MB)<input type="file" name="poster" accept="image/png,image/jpeg,image/webp"></label>
 </div>
 <label>Deskripsi lengkap<textarea name="description" minlength="25" required rows="5" placeholder="Syarat, ketentuan, tujuan, tahapan..."> <?=e(trim((string)($r['description']??'')))?></textarea></label>
 <p class="help">Harga publikasi Rp5.000 / Rp10.000 / Rp15.000 hanya untuk pengajuan penyelenggara. Unggahan oleh admin diterbitkan tanpa pembayaran.</p>
 <button class="primary">Simpan <?=$type?></button>
 </form>
 <?php
}
