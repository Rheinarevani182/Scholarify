<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship};
use App\Services\{OpportunityData,SubmissionHistory};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class SubmissionController extends Controller {
 public function mine(Request $r){
  $user=$r->user()->id;
  $competitions=Competition::where('user_id',$user)->latest()->get()->map(fn($x)=>array_merge($x->toArray(),['item_type'=>'competition']));
  $scholarships=Scholarship::where('user_id',$user)->latest()->get()->map(fn($x)=>array_merge($x->toArray(),['item_type'=>'scholarship']));
  $items=$competitions->concat($scholarships)->sortByDesc('created_at')->values();
  $histories=DB::table('submission_histories')->whereIn('item_id',$items->pluck('id'))->orderBy('id')->get()->groupBy(fn($h)=>$h->item_type.':'.$h->item_id);
  return response()->json(['data'=>$items->map(fn($x)=>$x+['history'=>$histories->get($x['item_type'].':'.$x['id'],collect())->values()])]);
 }
 public function storeCompetition(Request $r){return $this->store($r,'competition');}
 public function storeScholarship(Request $r){return $this->store($r,'scholarship');}
 public function reviseCompetition(Request $r,Competition $competition){return $this->revise($r,'competition',$competition);}
 public function reviseScholarship(Request $r,Scholarship $scholarship){return $this->revise($r,'scholarship',$scholarship);}
 private function revise(Request $r,string $type,$item){
  abort_unless((int)$item->user_id===(int)$r->user()->id,403);
  abort_unless($r->user()->organizerProfile?->status==='approved',403);
  $v=OpportunityData::fields($r,$type);
  abort_unless($v['geographic_level']===$item->geographic_level,422,'Wilayah pengajuan revisi harus tetap sama dengan tagihan awal.');
  DB::transaction(function()use($r,$type,$item,$v){
   $record=$item->newQuery()->whereKey($item->id)->lockForUpdate()->firstOrFail();
   abort_unless($record->status==='rejected',409,'Hanya pengajuan ditolak yang dapat diajukan ulang.');
   $record->update($v+['status'=>'pending_review','review_note'=>null]);
   SubmissionHistory::add($type,$record->id,'pending_review',$r->user()->id,'Pengajuan diperbaiki dan diajukan kembali tanpa pembayaran ulang.');
  });return response()->json(['message'=>'Perbaikan dikirim ke admin.','data'=>$item->fresh()]);
 }
 private function store(Request $r,string $type){
  $profile=$r->user()->organizerProfile;
  abort_unless($profile&&$profile->status==='approved',403,'Profil penyelenggara belum disetujui.');
  $data=OpportunityData::fields($r,$type);
  $data=array_merge($data,[
   'user_id'=>$r->user()->id,'organizer_profile_id'=>$profile->id,
   'publication_fee'=>OpportunityData::PRICES[$data['geographic_level']],
   'payment_status'=>'unpaid','status'=>'awaiting_payment',
  ]);
  if($type==='competition')$data['organizer_name']=$profile->organization_name;
  else {
   $data['published']=false;
   $data['category']='Beasiswa';
   $data['provider']=$profile->organization_name;
   $data['level']=$data['level']??'Umum';
  }
  $model=DB::transaction(function()use($type,$data,$r){
   $model=($type==='competition'?Competition::class:Scholarship::class)::create($data);
   SubmissionHistory::add($type,$model->id,'awaiting_payment',$r->user()->id,'Pengajuan dibuat. Menunggu pembayaran biaya publikasi.');return $model;
  });
  return response()->json(['message'=>'Pengajuan berhasil disimpan. Buka Pengajuan Saya untuk melanjutkan.','data'=>$model],201);
 }
}
