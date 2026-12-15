<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\Competition;
use App\Models\Scholarship;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BookmarkController extends Controller
{
    public function index(Request $request)
    {
        $items=DB::table('bookmarks')->where('user_id',$request->user()->id)->latest()->get();
        $result=$items->map(function($item) {
            $obj=$item->item_type==='competition'
                ? Competition::where('id',$item->item_id)->where('status','approved')->first()
                : Scholarship::where('id',$item->item_id)->where('published',true)->where('status','approved')->first();
            return $obj ? ['type'=>$item->item_type,'data'=>$obj] : null;
        })->filter()->values();
        return response()->json(['data'=>$result]);
    }
    public function status(Request $request)
    {
        $v=$request->validate(['item_type'=>'required|in:competition,scholarship','item_id'=>'required|integer|min:1']);
        return response()->json(['bookmarked'=>DB::table('bookmarks')
            ->where('user_id',$request->user()->id)->where('item_type',$v['item_type'])
            ->where('item_id',$v['item_id'])->exists()]);
    }
    public function toggle(Request $request)
    {
        $input=$request->validate(['item_type'=>'required|in:competition,scholarship','item_id'=>'required|integer|min:1']);
        $model=$input['item_type']==='competition' ? Competition::find($input['item_id']) : Scholarship::find($input['item_id']);
        abort_unless($model && ($input['item_type']==='competition' ? $model->status==='approved' : ($model->published&&$model->status==='approved')),404);
        $key=['user_id'=>$request->user()->id,'item_type'=>$input['item_type'],'item_id'=>$input['item_id']];
        $deleted=DB::table('bookmarks')->where($key)->delete();
        if (!$deleted) DB::table('bookmarks')->insert($key+['created_at'=>now(),'updated_at'=>now()]);
        return response()->json(['bookmarked'=>!$deleted]);
    }
}
