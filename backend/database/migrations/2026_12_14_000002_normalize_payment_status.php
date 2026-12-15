<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
return new class extends Migration {
 public function up():void {
  DB::table('payments')->where('status','demo_paid')->update(['status'=>'paid']);
  DB::table('payments')->where('status','demo_pending')->update(['status'=>'pending']);
  foreach(['competitions','scholarships'] as $table)DB::table($table)->where('payment_status','demo_paid')->update(['payment_status'=>'paid']);
 }
 public function down():void {}
};
