<?php
namespace App\Services;
use Illuminate\Support\Facades\DB;
class SubmissionHistory {
 public static function add(string $type,int $id,string $status,?int $actor,?string $note=null):void {
  DB::table('submission_histories')->insert(['item_type'=>$type,'item_id'=>$id,'status'=>$status,'actor_id'=>$actor,'note'=>$note,'created_at'=>now(),'updated_at'=>now()]);
 }
}
