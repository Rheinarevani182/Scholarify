<?php
namespace App\Http\Controllers\Web;
use App\Http\Controllers\Controller;
use App\Models\Competition;
use App\Models\OrganizerProfile;
use App\Models\Payment;
use App\Models\Scholarship;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class AdminController extends Controller
{
    private function audit(Request $r, string $action, string $type, int $id, array $detail=[]): void
    {
        DB::table('audit_logs')->insert(['user_id'=>$r->user()->id,'action'=>$action,'entity_type'=>$type,
            'entity_id'=>$id,'detail'=>json_encode($detail),'created_at'=>now(),'updated_at'=>now()]);
    }
    public function dashboard()
    {
        return view('admin.dashboard', [
            'stats'=>[
                'users'=>User::count(), 'pending'=>Competition::where('status','pending_review')->count(),
                'published'=>Competition::where('status','approved')->count(),
                'revenue'=>Payment::where('status','paid')->sum('amount'),
                'organizers'=>OrganizerProfile::where('status','pending')->count(),
                'scholarships'=>Scholarship::where('published',true)->count(),
            ],
            'pending'=>Competition::with('user')->where('status','pending_review')->latest()->limit(6)->get(),
            'payments'=>Payment::with('competition')->where('status','paid')->latest()->limit(5)->get(),
        ]);
    }
    public function competitions(Request $r)
    {
        $query=Competition::with('user')->latest();
        if ($r->filled('status')) $query->where('status',$r->input('status'));
        if ($r->filled('q')) $query->where('title','like','%'.$r->input('q').'%');
        return view('admin.competitions',['items'=>$query->paginate(15)->withQueryString()]);
    }
    public function competition(Request $r, Competition $competition)
    {
        return view('admin.competition',['item'=>$competition->load('user','organizerProfile','payments')]);
    }
    public function reviewCompetition(Request $r, Competition $competition)
    {
        $data=$r->validate(['decision'=>'required|in:approved,rejected', 'review_note'=>'nullable|string|max:2000']);
        if ($data['decision']==='rejected' && blank($data['review_note']??null)) return back()->withErrors(['review_note'=>'Alasan penolakan wajib diisi.']);
        abort_unless($competition->status==='pending_review' && $competition->payment_status==='paid',409,'Lomba belum siap direview.');
        $competition->update(['status'=>$data['decision'],'review_note'=>$data['review_note']??null]);
        $this->audit($r,'review_'.$data['decision'],'competition',$competition->id,['note'=>$data['review_note']??null]);
        return redirect()->route('admin.competitions')->with('ok','Keputusan moderasi telah disimpan.');
    }
    public function organizers()
    {
        return view('admin.organizers',['items'=>OrganizerProfile::with('user')->latest()->paginate(20)]);
    }
    public function reviewOrganizer(Request $r, OrganizerProfile $profile)
    {
        $data=$r->validate(['decision'=>'required|in:approved,rejected','review_note'=>'nullable|string|max:2000']);
        if ($data['decision']==='rejected' && blank($data['review_note']??null)) return back()->withErrors(['review_note'=>'Alasan penolakan wajib diisi.']);
        abort_unless($profile->status==='pending',409,'Pengajuan ini sudah diproses.');
        DB::transaction(function () use ($r,$profile,$data) {
            $profile->update(['status'=>$data['decision'],'review_note'=>$data['review_note']??null]);
            if ($data['decision']==='approved') $profile->user()->update(['role'=>'organizer']);
            $this->audit($r,'organizer_'.$data['decision'],'organizer_profile',$profile->id);
        });
        return back()->with('ok','Profil organizer diperbarui.');
    }
    public function scholarships(Request $r)
    {
        return view('admin.scholarships',['items'=>Scholarship::latest()->paginate(20)]);
    }
    public function storeScholarship(Request $r)
    {
        $data=$r->validate([
            'title'=>'required|string|min:5|max:200','provider'=>'required|string|max:200',
            'level'=>'required|string|max:40','location_type'=>'required|in:domestic,international',
            'description'=>'required|string|min:20|max:8000','benefit'=>'nullable|string|max:250',
            'registration_url'=>'required|url:http,https|max:2048','deadline'=>'required|date|after_or_equal:today',
            'poster'=>'nullable|image|mimes:jpg,jpeg,png,webp|max:3072',
        ]);
        unset($data['poster']);
        if ($r->hasFile('poster')) $data['poster_path']=$r->file('poster')->store('scholarships','public');
        $item=Scholarship::create($data+['published'=>true]);
        $this->audit($r,'create','scholarship',$item->id);
        return back()->with('ok','Beasiswa berhasil diterbitkan.');
    }
    public function toggleScholarship(Request $r, Scholarship $scholarship)
    {
        $scholarship->update(['published'=>!$scholarship->published]);
        $this->audit($r,'toggle_published','scholarship',$scholarship->id);
        return back()->with('ok','Status publikasi beasiswa diperbarui.');
    }
    public function payments()
    {
        return view('admin.payments',['items'=>Payment::with('competition')->latest()->paginate(20)]);
    }
    public function reports()
    {
        return view('admin.reports',['items'=>DB::table('reports')->join('competitions','competitions.id','=','reports.competition_id')
            ->select('reports.*','competitions.title')->orderByDesc('reports.created_at')->paginate(20)]);
    }
    public function resolveReport(Request $r, int $id)
    {
        DB::table('reports')->where('id',$id)->update(['status'=>'resolved','updated_at'=>now()]);
        $this->audit($r,'resolve','report',$id);
        return back()->with('ok','Laporan ditandai selesai.');
    }
    public function localDemoPaid(Request $r, Competition $competition)
    {
        abort_unless(app()->environment('local') && config('scholarify.allow_local_demo_paid'),403);
        abort_unless($competition->status==='awaiting_payment',409);
        DB::transaction(function () use ($competition,$r) {
            Payment::create(['competition_id'=>$competition->id,'user_id'=>$competition->user_id,
                'order_id'=>'DEMO-'.$competition->id.'-'.strtoupper(bin2hex(random_bytes(4))),
                'amount'=>$competition->publication_fee,'status'=>'paid','provider'=>'local_demo','paid_at'=>now()]);
            $competition->update(['status'=>'pending_review','payment_status'=>'paid']);
            $this->audit($r,'local_demo_payment','competition',$competition->id);
        });
        return back()->with('ok','Simulasi pembayaran lokal berhasil. Tidak ada uang yang ditransfer.');
    }
}
