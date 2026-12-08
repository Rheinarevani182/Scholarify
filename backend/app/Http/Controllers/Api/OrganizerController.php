<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\OrganizerProfile;
use Illuminate\Http\Request;

class OrganizerController extends Controller
{
    public function apply(Request $request)
    {
        $data=$request->validate([
            'organization_name'=>'required|string|min:3|max:180',
            'contact_phone'=>'required|string|min:8|max:35',
            'website'=>'nullable|url|max:255',
            'description'=>'nullable|string|max:1500',
        ]);
        $existing=$request->user()->organizerProfile;
        if ($existing && $existing->status==='approved') return response()->json(['message'=>'Akun sudah diverifikasi.'],409);
        $profile=OrganizerProfile::updateOrCreate(['user_id'=>$request->user()->id], array_merge($data,['status'=>'pending','review_note'=>null]));
        return response()->json(['message'=>'Profil penyelenggara menunggu verifikasi admin.','data'=>$profile]);
    }
}
