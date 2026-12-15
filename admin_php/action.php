<?php
require __DIR__.'/lib.php';mustLogin();
if($_SERVER['REQUEST_METHOD']!=='POST'){http_response_code(405);exit;}
checkCsrf();
$action=(string)($_POST['action']??'');$id=(int)($_POST['id']??0);
$decision=(string)($_POST['decision']??'');$note=trim((string)($_POST['review_note']??''));
$target='overview';$path='';$payload=[];$multipart=false;
switch($action){
 case 'report_review':$target='reports';$path='/admin/reports/'.$id.'/review';$payload=['decision'=>$decision,'admin_note'=>trim((string)($_POST['admin_note']??''))];break;
 case 'appearance_update':$target='appearance';$path='/admin/appearance';$payload=['merchant_name'=>trim((string)($_POST['merchant_name']??''))];$multipart=true;break;
 case 'organizer_review':$target='organizers';$path='/admin/organizers/'.$id.'/review';$payload=['decision'=>$decision,'review_note'=>$note];break;
 case 'competition_review':$target='competitions';$path='/admin/competitions/'.$id.'/review';$payload=['decision'=>$decision,'review_note'=>$note];break;
 case 'scholarship_review':$target='scholarships';$path='/admin/scholarships/'.$id.'/review';$payload=['decision'=>$decision,'review_note'=>$note];break;
 case 'competition_toggle':$target='competitions';$path='/admin/competitions/'.$id.'/toggle';$payload=['active'=>(int)($_POST['active']??0)];break;
 case 'scholarship_toggle':$target='scholarships';$path='/admin/scholarships/'.$id.'/toggle';$payload=['active'=>(int)($_POST['active']??0)];break;
 case 'competition_create':case 'scholarship_create':case 'competition_update':case 'scholarship_update':
  $type=str_starts_with($action,'competition')?'competitions':'scholarships';
  $target=$type;$editing=str_ends_with($action,'update');
  $path='/admin/'.$type.($editing?'/'.$id.'/update':'');
  $allowed=['title','organizer_name','provider','category','geographic_level','audience','mode','participation_fee','participant_fee_amount','description','registration_url','deadline','starts_at','prize','level','location_type','benefit','source_url','poster_external_url','registration_mode'];
  foreach($allowed as $key){if(isset($_POST[$key]))$payload[$key]=trim((string)$_POST[$key]);}
  $multipart=true;break;
 default:http_response_code(400);exit('Aksi tidak dikenal.');
}
if($id<1 && in_array($action,['report_review','organizer_review','competition_review','scholarship_review','competition_toggle','scholarship_toggle','competition_update','scholarship_update'],true)){http_response_code(400);exit('ID tidak valid.');}
$res=$multipart?apiForm($path,$payload):api('POST',$path,$payload);
$message=$res['body']['message']??'Permintaan gagal';
if(!$res['ok'] && !empty($res['body']['errors'])){
 $first=reset($res['body']['errors']);if(is_array($first))$message=implode('; ',$first);
}
flash(($res['ok']?'✓ ':'! ').$message.(!$res['ok']?' (HTTP '.$res['status'].')':''));
redirectTo($target);
