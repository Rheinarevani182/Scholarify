<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Services\Appearance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class AppearanceController extends Controller {
 public function show(){return response()->json(['data'=>Appearance::all()]);}
 public function update(Request $r){
  abort_unless($r->user()?->role==='admin',403);
  $v=$r->validate(['competition_banner'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:5120','scholarship_banner'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:5120','qris'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:5120','merchant_name'=>'nullable|string|max:120']);
  DB::transaction(function()use($r,$v){
   foreach(['competition_banner','scholarship_banner','qris','merchant_name'] as $key){
    if($r->hasFile($key))$value=$r->file($key)->store('branding','public');
    elseif($key==='merchant_name'&&isset($v[$key]))$value=$v[$key];else continue;
    DB::table('site_settings')->updateOrInsert(['key'=>$key],['value'=>$value,'created_at'=>now(),'updated_at'=>now()]);
   }
  });return response()->json(['message'=>'Tampilan dan QRIS berhasil diperbarui.','data'=>Appearance::all()]);
 }
}
