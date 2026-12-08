<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship};
use App\Services\OpportunityData;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class SubmissionController extends Controller {
 public function mine(Request $r){
  $user=$r->user()->id;
  $competitions=Competition::where('user_id',$user)->latest()->get()->map(fn($x)=>array_merge($x->toArray(),['item_type'=>'competition']));
  $scholarships=Scholarship::where('user_id',$user)->latest()->get()->map(fn($x)=>array_merge($x->toArray(),['item_type'=>'scholarship']));
  return response()->json(['data'=>$competitions->concat($scholarships)->sortByDesc('created_at')->values()]);
 }
 public function storeCompetition(Request $r){return $this->store($r,'competition');}
 public function storeScholarship(Request $r){return $this->store($r,'scholarship');}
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
  $model=DB::transaction(fn()=>($type==='competition'?Competition::class:Scholarship::class)::create($data));
  return response()->json(['message'=>'Pengajuan berhasil disimpan. Buka Pengajuan Saya untuk melanjutkan.','data'=>$model],201);
 }
}
