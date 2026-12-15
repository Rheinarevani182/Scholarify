<?php
namespace App\Services;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
class OpportunityData {
 public const PRICES=['province'=>5000,'national'=>10000,'international'=>15000];
 public static function fields(Request $r,string $type):array {
  $base=[
   'title'=>'required|string|min:5|max:200',
   'geographic_level'=>['required',Rule::in(array_keys(self::PRICES))],
   'audience'=>'required|in:pelajar,mahasiswa,umum',
   'mode'=>'required|in:online,offline,hybrid',
   'participation_fee'=>'required|in:free,paid',
   'participant_fee_amount'=>'required_if:participation_fee,paid|nullable|integer|min:1|max:100000000',
   'description'=>'required|string|min:25|max:8000',
   'registration_url'=>'required_unless:registration_mode,internal|nullable|url:http,https|max:2048',
   'registration_mode'=>'nullable|in:internal,external',
   'deadline'=>'required|date|after_or_equal:today',
   'poster'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:3072',
   'poster_external_url'=>'nullable|url:http,https|max:2048',
   'source_url'=>'nullable|url:http,https|max:2048',
  ];
  $extra=$type==='competition' ? [
   'category'=>'required|string|max:80','starts_at'=>'nullable|date', 'prize'=>'nullable|string|max:250',
  ] : [
   'category'=>'nullable|string|max:80', 'level'=>'required|string|max:40',
   'location_type'=>'required|in:domestic,international', 'benefit'=>'nullable|string|max:250',
   'provider'=>'required|string|max:200',
  ];
  $validated=$r->validate($base+$extra);
  unset($validated['poster']);
  $validated['registration_mode']=$validated['registration_mode']??'external';
  if($validated['registration_mode']==='internal')$validated['registration_url']='https://example.invalid/registration';
  $validated['participant_fee_amount']=$validated['participation_fee']==='paid' ? (int)$validated['participant_fee_amount'] : null;
  if($r->hasFile('poster'))$validated['poster_path']=$r->file('poster')->store('posters','public');
  return $validated;
 }
 public static function setEditorialDefaults(array $data,string $type):array {
  return $data + ($type==='scholarship' ? ['category'=>'Beasiswa'] : []);
 }
}
