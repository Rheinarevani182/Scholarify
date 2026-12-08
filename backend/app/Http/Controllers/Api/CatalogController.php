<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship};
use Illuminate\Http\Request;
class CatalogController extends Controller {
 public function competitions(Request $request) {
  $v=$request->validate(['q'=>'nullable|string|max:150','category'=>'nullable|string|max:80','audience'=>'nullable|in:pelajar,mahasiswa,umum','geographic_level'=>'nullable|in:province,national,international','mode'=>'nullable|in:online,offline,hybrid','participation_fee'=>'nullable|in:free,paid','sort'=>'nullable|in:nearest,newest']);
  $q=Competition::where('status','approved')->whereDate('deadline','>=',today());
  if(filled($v['q']??null)){$term=addcslashes($v['q'],'%_\\');$q->where(fn($s)=>$s->where('title','like','%'.$term.'%')->orWhere('organizer_name','like','%'.$term.'%')->orWhere('category','like','%'.$term.'%')->orWhere('description','like','%'.$term.'%'));}
  foreach(['category','audience','geographic_level','mode','participation_fee'] as $field)if(filled($v[$field]??null))$q->where($field,$v[$field]);
  if(($v['sort']??'nearest')==='newest')$q->latest();else $q->orderBy('deadline');
  return response()->json($q->paginate(15));
 }
 public function competition(Competition $competition) {abort_unless($competition->status==='approved',404);return response()->json(['data'=>$competition]);}
 public function scholarships(Request $request) {
  $v=$request->validate(['q'=>'nullable|string|max:150','location_type'=>'nullable|in:domestic,international','level'=>'nullable|string|max:40','geographic_level'=>'nullable|in:province,national,international']);
  $q=Scholarship::where('published',true)->where('status','approved')->whereDate('deadline','>=',today());
  if(filled($v['q']??null)){$term=addcslashes($v['q'],'%_\\');$q->where(fn($s)=>$s->where('title','like','%'.$term.'%')->orWhere('provider','like','%'.$term.'%')->orWhere('description','like','%'.$term.'%')->orWhere('level','like','%'.$term.'%'));}
  foreach(['location_type','level','geographic_level'] as $k)if(filled($v[$k]??null))$q->where($k,$v[$k]);
  return response()->json($q->orderBy('deadline')->paginate(15));
 }
 public function scholarship(Scholarship $scholarship) {abort_unless($scholarship->published && $scholarship->status==='approved',404);return response()->json(['data'=>$scholarship]);}
}
