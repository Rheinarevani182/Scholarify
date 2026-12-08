<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship,Payment};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
class PaymentController extends Controller {
 private function testOnly():void{abort_unless(config('scholarify.payment_mode')==='demo',403,'Penerimaan pembayaran nyata belum diaktifkan.');}
 public function checkoutCompetition(Request $r,Competition $competition){return $this->checkout($r,'competition',$competition);}
 public function checkoutScholarship(Request $r,Scholarship $scholarship){return $this->checkout($r,'scholarship',$scholarship);}
 public function confirmCompetition(Request $r,Competition $competition){return $this->confirm($r,'competition',$competition);}
 public function confirmScholarship(Request $r,Scholarship $scholarship){return $this->confirm($r,'scholarship',$scholarship);}
 private function checkout(Request $r,string $type,$item){
  $this->testOnly();abort_unless((int)$item->user_id===(int)$r->user()->id,403);
  abort_unless($item->status==='awaiting_payment',409,'Pengajuan sudah diproses.');
  $key= $type.'_id';
  $payment=DB::transaction(function()use($r,$item,$key){
   $p=Payment::where($key,$item->id)->lockForUpdate()->first();if($p)return $p;
   return Payment::create([$key=>$item->id,'user_id'=>$r->user()->id,'order_id'=>'TEST-'.$key.'-'.$item->id.'-'.Str::upper(Str::random(7)), 'amount'=>$item->publication_fee,'provider'=>'internal_test','status'=>'demo_pending']);
  });
  return response()->json(['payment_id'=>$payment->id,'amount'=>$payment->amount,'status'=>$payment->status,'message'=>'Ini adalah alur pengujian. Tidak ada uang sungguhan yang ditagih.']);
 }
 private function confirm(Request $r,string $type,$item){
  $this->testOnly();abort_unless((int)$item->user_id===(int)$r->user()->id,403);
  $model=$type==='competition'?Competition::class:Scholarship::class;$key=$type.'_id';
  DB::transaction(function()use($item,$model,$key){
   $record=$model::whereKey($item->id)->lockForUpdate()->firstOrFail();
   abort_unless($record->status==='awaiting_payment',409,'Pengajuan telah diproses.');
   $p=Payment::where($key,$record->id)->lockForUpdate()->first();
   abort_unless($p && $p->status==='demo_pending' && (int)$p->amount===(int)$record->publication_fee,409,'Buat tagihan uji terlebih dahulu.');
   $p->update(['status'=>'demo_paid','paid_at'=>now(),'provider_payload'=>['no_real_money'=>true]]);
   $record->update(['payment_status'=>'demo_paid','status'=>'pending_review']);
  });
  return response()->json(['message'=>'Pengajuan diteruskan ke admin untuk ditinjau. Tidak ada uang sungguhan yang diproses.']);
 }
}
