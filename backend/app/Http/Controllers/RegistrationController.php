<?php
namespace App\Http\Controllers;
use App\Models\{Competition,Scholarship};
use Illuminate\Http\Request;
use Illuminate\Support\Str;
class RegistrationController extends Controller {
 private function item(string $type,int $id){
  $item=($type==='competition'?Competition::class:Scholarship::class)::findOrFail($id);
  abort_unless($item->registration_mode==='internal'&&$item->status==='approved'&&($type==='competition'||$item->published),404);
  abort_if($item->deadline->isBefore(today()),410,'Pendaftaran sudah ditutup.');return $item;
 }
 public function show(string $type,int $id){return view('registration.form',['item'=>$this->item($type,$id),'type'=>$type]);}
 public function submit(Request $r,string $type,int $id){
  $item=$this->item($type,$id);
  $r->validate(['name'=>'required|string|min:2|max:120','email'=>'required|email|max:180','institution'=>'required|string|min:2|max:180','agreement'=>'accepted']);
  // Presentation form: validate and show confirmation, never forward to an institution.
  return view('registration.form',['item'=>$item,'type'=>$type,'receipt'=>'REG-'.now()->format('ymd').'-'.Str::upper(Str::random(7))]);
 }
}
