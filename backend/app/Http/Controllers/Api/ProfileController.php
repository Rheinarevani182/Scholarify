<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
class ProfileController extends Controller {
 public function update(Request $r) {
  $u=$r->user();
  $v=$r->validate(['name'=>'required|string|min:2|max:120','email'=>['required','email','max:190',Rule::unique('users','email')->ignore($u->id)]]);
  $u->update($v);
  return response()->json(['message'=>'Profil berhasil diperbarui.','user'=>$u->fresh()->load('organizerProfile')]);
 }
 public function password(Request $r) {
  $v=$r->validate(['current_password'=>'required|string','password'=>'required|string|min:10|confirmed']);
  if(!Hash::check($v['current_password'],$r->user()->password))throw ValidationException::withMessages(['current_password'=>['Password lama tidak cocok.']]);
  $r->user()->update(['password'=>$v['password']]);
  $r->user()->tokens()->where('id','!=',$r->user()->currentAccessToken()?->id)->delete();
  return response()->json(['message'=>'Password berhasil diubah.']);
 }
}
