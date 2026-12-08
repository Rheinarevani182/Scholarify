<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\Competition;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
class ReportController extends Controller
{
    public function store(Request $request)
    {
        $data=$request->validate(['competition_id'=>'required|integer|exists:competitions,id', 'reason'=>'required|string|max:100', 'details'=>'nullable|string|max:2000']);
        abort_unless(Competition::whereKey($data['competition_id'])->where('status','approved')->exists(),404);
        DB::table('reports')->insert($data+['user_id'=>$request->user()->id,'status'=>'open','created_at'=>now(),'updated_at'=>now()]);
        return response()->json(['message'=>'Laporan diterima.'],201);
    }
}
