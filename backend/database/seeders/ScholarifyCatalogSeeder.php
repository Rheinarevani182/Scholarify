<?php
namespace Database\Seeders;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Models\{User,OrganizerProfile,Competition,Scholarship,Payment};
class ScholarifyCatalogSeeder extends Seeder {
 public function run():void {
  if(!app()->environment(['local','testing']) || config('scholarify.payment_mode')!=='demo')throw new \RuntimeException('Paket data presentasi hanya untuk APP_ENV=local/testing dan SCHOLARIFY_PAYMENT_MODE=demo.');
  $admin=User::where('role','admin')->first();
  if(!$admin)throw new \RuntimeException('Buat admin dahulu: php artisan scholarify:admin');
  $rows=json_decode(file_get_contents(database_path('data/scholarify_catalog.json')),true,512,JSON_THROW_ON_ERROR);
  DB::transaction(function()use($rows,$admin){
   foreach($rows as $r){
    $email=$r['pengaju_email'];$user=User::firstOrNew(['email'=>$email]);
    if($user->exists && $user->role==='admin')throw new \RuntimeException('Email contoh bertabrakan dengan akun admin.');
    if(!$user->exists)$user->password='Scholarify2026!';
    $user->name=$r['pengaju_nama'];$user->role='organizer';$user->save();
    $profile=OrganizerProfile::updateOrCreate(['user_id'=>$user->id],['organization_name'=>$r['penyelenggara'],'contact_phone'=>'080000000000','description'=>'Penyelenggara program '.$r['nama'],'status'=>'approved','review_note'=>'Identitas penyelenggara telah ditinjau oleh admin.']);
    $scholar=$r['jenis']==='Beasiswa';$class=$scholar?Scholarship::class:Competition::class;$type=$scholar?'scholarship':'competition';
    $fee=['province'=>5000,'national'=>10000,'international'=>15000][$r['tingkat']];
    $record=$class::where('title',$r['nama'])->lockForUpdate()->first();
    if($record && !$record->is_demo)throw new \RuntimeException('Judul bertabrakan dengan data non-demo: '.$r['nama']);
    $values=['user_id'=>$user->id,'organizer_profile_id'=>$profile->id,'title'=>$r['nama'],'category'=>$r['kategori'],'geographic_level'=>$r['tingkat'],'audience'=>$r['target'],'mode'=>$r['mode'],'participation_fee'=>'free','participant_fee_amount'=>null,'deadline'=>$r['batas_pendaftaran'],'description'=>$r['deskripsi'],'registration_mode'=>'internal','registration_url'=>'https://example.invalid/registration','status'=>'approved','payment_status'=>'paid','publication_fee'=>$fee,'review_note'=>'Pengajuan disetujui dan diterbitkan.','is_demo'=>true];
    if($scholar)$values+=['provider'=>$r['penyelenggara'],'level'=>$r['jenjang'],'location_type'=>$r['wilayah_beasiswa'],'benefit'=>$r['hadiah_manfaat'],'published'=>true];
    else $values+=['organizer_name'=>$r['penyelenggara'],'starts_at'=>$r['tanggal_pelaksanaan'],'prize'=>$r['hadiah_manfaat'],'poster_path'=>'posters/'.$r['poster']];
    if($record)$record->update($values);else $record=$class::create($values);
    $payment=Payment::firstOrNew([$type.'_id'=>$record->id]);
    if($payment->exists && !in_array($payment->provider,['internal_simulator','internal_test'],true))throw new \RuntimeException('Transaksi eksternal tidak diubah oleh paket presentasi.');
    if(!$payment->exists)$payment->order_id='SCH-CATALOG-'.strtoupper($r['kode']);
    $payment->fill(['user_id'=>$user->id,'amount'=>$fee,'status'=>'paid','provider'=>'internal_simulator','paid_at'=>$payment->paid_at??now(),'provider_payload'=>['mode'=>'demo','no_real_money'=>true,'dataset'=>'catalog_integrated_v2']])->save();
    foreach(['awaiting_payment'=>[$user->id,'Pengajuan dibuat oleh penyelenggara.'],'pending_review'=>[$user->id,'Pembayaran diterima. Menunggu peninjauan admin.'],'approved'=>[$admin->id,'Pengajuan disetujui dan diterbitkan.']] as $status=>[$actor,$note]){
     $key=['item_type'=>$type,'item_id'=>$record->id,'status'=>$status];
     // Upsert only this dataset's three canonical events; preserve other history.
     $event=DB::table('submission_histories')->where($key)->orderBy('id')->first();
     $v=['actor_id'=>$actor,'note'=>$note,'updated_at'=>now()];
     if($event)DB::table('submission_histories')->where('id',$event->id)->update($v);
     else DB::table('submission_histories')->insert($key+$v+['created_at'=>now()]);
    }
   }
  });
  $this->command?->info('Selesai: 10 program, 10 pengaju terverifikasi, 10 transaksi PAID, dan riwayat terhubung.');
 }
}
