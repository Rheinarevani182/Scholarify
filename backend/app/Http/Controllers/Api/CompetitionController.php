<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\Competition;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class CompetitionController extends Controller
{
    private const PRICE=['province'=>5000,'national'=>10000,'international'=>15000];
    public function mine(Request $request)
    {
        return response()->json($request->user()->id
            ? Competition::where('user_id',$request->user()->id)->latest()->paginate(20)
            : []);
    }
    public function store(Request $request)
    {
        $profile=$request->user()->organizerProfile;
        abort_unless($profile && $profile->status==='approved',403,'Profil penyelenggara belum disetujui admin.');
        $data=$request->validate([
            'title'=>'required|string|min:5|max:200',
            'category'=>'required|string|max:80',
            'geographic_level'=>['required',Rule::in(array_keys(self::PRICE))],
            'audience'=>'required|in:pelajar,mahasiswa,umum',
            'mode'=>'required|in:online,offline,hybrid',
            'participation_fee'=>'required|in:free,paid',
            'description'=>'required|string|min:25|max:8000',
            'registration_url'=>'required|url:http,https|max:2048',
            'deadline'=>'required|date|after_or_equal:today',
            'starts_at'=>'nullable|date|before_or_equal:deadline',
            'prize'=>'nullable|string|max:250',
            'poster'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:3072',
        ]);
        unset($data['poster']);
        if ($request->hasFile('poster')) $data['poster_path']=$request->file('poster')->store('posters','public');
        $competition=DB::transaction(function () use ($request,$profile,$data) {
            return Competition::create(array_merge($data,[
                'user_id'=>$request->user()->id,
                'organizer_profile_id'=>$profile->id,
                'organizer_name'=>$profile->organization_name,
                'publication_fee'=>self::PRICE[$data['geographic_level']],
                'payment_status'=>'unpaid','status'=>'awaiting_payment',
            ]));
        });
        return response()->json(['message'=>'Pengajuan tersimpan. Lanjutkan pembayaran.','data'=>$competition],201);
    }
}
