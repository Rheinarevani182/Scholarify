<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class ReportController extends Controller {
 public function store(Request $r){
  $v=$r->validate(['item_type'=>'required|in:competition,scholarship','item_id'=>'required|integer|min:1','reason'=>'required|in:Dugaan penipuan,Informasi tidak sesuai,Tautan bermasalah,Konten tidak pantas,Lainnya','details'=>'required|string|min:15|max:2000']);
  $item=($v['item_type']==='competition'?Competition::class:Scholarship::class)::findOrFail($v['item_id']);
  abort_unless($item->status==='approved'&&($v['item_type']==='competition'||$item->published),404,'Informasi sudah tidak ditampilkan.');
  $key=$v['item_type'].'_id';
  return DB::transaction(function()use($r,$v,$key,$item){
   // Serialize reports from one account, including duplicate taps.
   DB::table('users')->where('id',$r->user()->id)->lockForUpdate()->first();
   $existing=DB::table('reports')->where('user_id',$r->user()->id)->where($key,$item->id)->whereIn('status',['open','investigating'])->first();
   if($existing)return response()->json(['message'=>'Laporanmu sebelumnya masih ditinjau.','id'=>$existing->id],200);
   $id=DB::table('reports')->insertGetId(['user_id'=>$r->user()->id,$key=>$item->id,'reason'=>$v['reason'],'details'=>$v['details'],'status'=>'open','created_at'=>now(),'updated_at'=>now()]);
   return response()->json(['message'=>'Laporan terkirim. Tim Scholarify akan meninjau informasi ini.','id'=>$id],201);
  });
 }
 public function mine(Request $r){return response()->json(['data'=>$this->query()->where('reports.user_id',$r->user()->id)->orderByDesc('reports.id')->get()]);}
 public static function query(){return DB::table('reports')->leftJoin('competitions','reports.competition_id','=','competitions.id')->leftJoin('scholarships','reports.scholarship_id','=','scholarships.id')->leftJoin('users','reports.user_id','=','users.id')->select('reports.*','users.name as reporter_name','users.email as reporter_email')->selectRaw("COALESCE(competitions.title,scholarships.title) as title, CASE WHEN reports.competition_id IS NOT NULL THEN 'competition' ELSE 'scholarship' END as item_type");}
}
