<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{User,OrganizerProfile,Competition,Scholarship,Payment};
use App\Services\OpportunityData;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class AdminApiController extends Controller {
 private function guard(Request $r):void{abort_unless($r->user()?->role==='admin',403,'Hanya admin.');}
 private function audit(Request $r,string $action,string $kind,int $id):void{
  DB::table('audit_logs')->insert(['user_id'=>$r->user()->id,'action'=>$action,'entity_type'=>$kind,'entity_id'=>$id,'created_at'=>now(),'updated_at'=>now()]);
 }
 public function overview(Request $r){$this->guard($r);
  $trend=DB::table('competitions')->selectRaw("DATE_FORMAT(created_at,'%Y-%m') period,COUNT(*) total")
   ->where('created_at','>=',now()->subMonths(5)->startOfMonth())->groupBy('period')->orderBy('period')->get();
  return response()->json(['stats'=>[
   'users'=>User::count(),'organizers_total'=>OrganizerProfile::count(),'organizers_pending'=>OrganizerProfile::where('status','pending')->count(),
   'competitions_pending'=>Competition::where('status','pending_review')->count(),
   'scholarships_pending'=>Scholarship::where('status','pending_review')->count(),
   'competitions_published'=>Competition::where('status','approved')->count(),
   'scholarships_published'=>Scholarship::where('status','approved')->where('published',true)->count(),
   'test_payments'=>Payment::where('status','demo_paid')->count(),
   'test_amount'=>Payment::where('status','demo_paid')->sum('amount'),
  ],'trend'=>$trend]);
 }
 public function organizers(Request $r){$this->guard($r);return OrganizerProfile::with('user:id,name,email,role')->latest()->paginate(50);}
 public function users(Request $r){$this->guard($r);return User::with('organizerProfile')->select('id','name','email','role','created_at')->latest()->paginate(50);}
 public function reviewOrganizer(Request $r,OrganizerProfile $profile){$this->guard($r);
  $v=$r->validate(['decision'=>'required|in:approved,rejected','review_note'=>'nullable|string|max:2000']);
  if($v['decision']==='rejected'&&blank($v['review_note']??null))return response()->json(['message'=>'Alasan penolakan wajib diisi.'],422);
  abort_unless($profile->status==='pending',409,'Sudah ditinjau.');
  DB::transaction(function()use($r,$profile,$v){
   $profile->update(['status'=>$v['decision'],'review_note'=>$v['review_note']??null]);
   if($v['decision']==='approved')$profile->user()->update(['role'=>'organizer']);
   $this->audit($r,'organizer_'.$v['decision'],'organizer_profile',$profile->id);
  });return response()->json(['message'=>'Verifikasi penyelenggara tersimpan.']);
 }
 public function competitions(Request $r){$this->guard($r);$q=Competition::with('user:id,name,email','organizerProfile')->latest();
  if($r->filled('status'))$q->where('status',$r->input('status'));
  if($r->filled('q'))$q->where('title','like','%'.$r->input('q').'%');
  return $q->paginate(50);
 }
 public function scholarships(Request $r){$this->guard($r);$q=Scholarship::with('user:id,name,email','organizerProfile')->latest();
  if($r->filled('status'))$q->where('status',$r->input('status'));
  return $q->paginate(50);
 }
 public function reviewCompetition(Request $r,Competition $competition){return $this->review($r,'competition',$competition);}
 public function reviewScholarship(Request $r,Scholarship $scholarship){return $this->review($r,'scholarship',$scholarship);}
 private function review(Request $r,string $type,$item){$this->guard($r);
  $v=$r->validate(['decision'=>'required|in:approved,rejected','review_note'=>'nullable|string|max:2000']);
  if($v['decision']==='rejected'&&blank($v['review_note']??null))return response()->json(['message'=>'Alasan penolakan wajib diisi.'],422);
  abort_unless($item->status==='pending_review'&&$item->payment_status==='demo_paid',409,'Pengajuan belum sampai tahap peninjauan.');
  $values=['status'=>$v['decision'],'review_note'=>$v['review_note']??null];
  if($type==='scholarship')$values['published']=$v['decision']==='approved';
  $item->update($values);$this->audit($r,$type.'_'.$v['decision'],$type,$item->id);
  return response()->json(['message'=>'Hasil moderasi berhasil disimpan.']);
 }
 public function storeCompetition(Request $r){return $this->store($r,'competition');}
 public function storeScholarship(Request $r){return $this->store($r,'scholarship');}
 private function store(Request $r,string $type){$this->guard($r);
  $v=OpportunityData::fields($r,$type);$v['user_id']=$r->user()->id;
  $v['status']='approved';$v['payment_status']='not_required';$v['publication_fee']=0;
  // A URL supplied by an admin is not automatically verified.
  if($type==='competition'){
    $v['organizer_name']=$r->input('organizer_name') ?: 'Penyelenggara Resmi';
    $record=Competition::create($v);
  } else {
    $v['published']=true;$v['category']='Beasiswa';
    $record=Scholarship::create($v);
  }
  $this->audit($r,'create',$type,$record->id);
  return response()->json(['message'=>'Informasi berhasil diterbitkan.','data'=>$record],201);
 }
 public function updateCompetition(Request $r,Competition $competition){return $this->update($r,'competition',$competition);}
 public function updateScholarship(Request $r,Scholarship $scholarship){return $this->update($r,'scholarship',$scholarship);}
 private function update(Request $r,string $type,$item){$this->guard($r);
  $v=OpportunityData::fields($r,$type);
  if($type==='competition' && $r->filled('organizer_name'))$v['organizer_name']=$r->input('organizer_name');
  if($type==='scholarship')$v['provider']=$r->input('provider');
  // Keep verification timestamp unchanged; entering a URL alone is not verification.
  $item->update($v);$this->audit($r,'edit',$type,$item->id);
  return response()->json(['message'=>'Informasi berhasil diperbarui.','data'=>$item->fresh()]);
 }
 public function toggleScholarship(Request $r,Scholarship $scholarship){$this->guard($r);
  abort_unless($scholarship->status==='approved',409,'Hanya beasiswa disetujui yang bisa ditampilkan.');
  $scholarship->update(['published'=>!$scholarship->published]);$this->audit($r,'toggle','scholarship',$scholarship->id);
  return response()->json(['message'=>'Status publikasi diubah.']);
 }
 public function toggleCompetition(Request $r,Competition $competition){$this->guard($r);
  $v=$r->validate(['active'=>'required|boolean']);
  abort_unless(in_array($competition->status,['approved','hidden'],true),409,'Hanya lomba terbit yang dapat diubah.');
  $competition->update(['status'=>$v['active']?'approved':'hidden']);$this->audit($r,'toggle','competition',$competition->id);
  return response()->json(['message'=>'Status publikasi diubah.']);
 }
 public function payments(Request $r){$this->guard($r);return Payment::with('competition:id,title','scholarship:id,title','user:id,name,email')->latest()->paginate(50);}
 public function reports(Request $r){$this->guard($r);return DB::table('reports')->orderByDesc('id')->limit(100)->get();}
}
