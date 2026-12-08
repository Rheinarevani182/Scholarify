<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $data = $request->validate([
            'name'=>['required','string','min:2','max:120'],
            'email'=>['required','email','max:190','unique:users,email'],
            'password'=>['required','string','min:8','confirmed'],
        ]);
        $user = User::create($data); // role remains user; never accept client-provided role
        $token = $user->createToken('scholarify-mobile')->plainTextToken;
        return response()->json(['user'=>$user->load('organizerProfile'), 'token'=>$token], 201);
    }
    public function login(Request $request)
    {
        $data = $request->validate(['email'=>'required|email', 'password'=>'required|string','client'=>'nullable|in:mobile,admin']);
        $user = User::where('email',$data['email'])->first();
        if (!$user || !Hash::check($data['password'],$user->password)) {
            throw ValidationException::withMessages(['email'=>['Email atau password salah.']]);
        }
        if (($data['client']??'mobile')==='admin' && $user->role!=='admin') return response()->json(['message'=>'Akses admin ditolak.'],403);
        return response()->json(['user'=>$user->load('organizerProfile'), 'token'=>$user->createToken(($data['client']??'mobile')==='admin'?'scholarify-admin':'scholarify-mobile')->plainTextToken]);
    }
    public function me(Request $request) { return response()->json(['user'=>$request->user()->load('organizerProfile')]); }
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()?->delete();
        return response()->json(['message'=>'Logout berhasil.']);
    }
}
