<?php
namespace App\Http\Controllers\Api;
use App\Http\Controllers\Controller;
use App\Models\{Competition,Scholarship,Payment};
use App\Services\{Appearance,SubmissionHistory};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
class PaymentController extends Controller {
 private function simulatorOnly():void {abort_unless(config('scholarify.payment_mode')==='demo',403,'Konfirmasi pembayaran belum tersedia. Hubungi admin.');}
 public function checkoutCompetition(Request $r,Competition $competition){return $this->checkout($r,'competition',$competition);}
 public function checkoutScholarship(Request $r,Scholarship $scholarship){return $this->checkout($r,'scholarship',$scholarship);}
 public function confirmCompetition(Request $r,Competition $competition){return $this->confirm($r,'competition',$competition);}
 public function confirmScholarship(Request $r,Scholarship $scholarship){return $this->confirm($r,'scholarship',$scholarship);}
 private function checkout(Request $r,string $type,$item){
  $this->simulatorOnly();abort_unless((int)$item->user_id===(int)$r->user()->id,403);
  $payment=DB::transaction(function()use($r,$type,$item){
   $record=$item->newQuery()->whereKey($item->id)->lockForUpdate()->firstOrFail();
   $p=Payment::where($type.'_id',$record->id)->first();
   if($p&&$p->status==='paid')return $p;
   abort_unless($record->status==='awaiting_payment',409,'Pengajuan sudah diproses.');
   return $p??Payment::create([$type.'_id'=>$record->id,'user_id'=>$r->user()->id,'order_id'=>'SCH-'.now()->format('ymd').'-'.Str::upper(Str::random(12)),'amount'=>$record->publication_fee,'provider'=>'internal_simulator','status'=>'pending']);
  });
  $appearance=Appearance::all();
  return response()->json(['payment_id'=>$payment->id,'order_id'=>$payment->order_id,'amount'=>(int)$payment->amount,'status'=>$payment->status,'qris_url'=>$appearance['qris_url'],'merchant_name'=>$appearance['merchant_name']]);
 }
 private function confirm(Request $r,string $type,$item){
  $this->simulatorOnly();abort_unless((int)$item->user_id===(int)$r->user()->id,403);
  DB::transaction(function()use($r,$item,$type){
   $record=$item->newQuery()->whereKey($item->id)->lockForUpdate()->firstOrFail();
   $p=Payment::where($type.'_id',$record->id)->lockForUpdate()->first();
   abort_unless($p,409,'Buka halaman pembayaran terlebih dahulu.');
   // A repeated click or network retry must never create a second payment/history.
   if($p->status==='paid')return;
   abort_unless($record->status==='awaiting_payment'&&$p->status==='pending'&&(int)$p->amount===(int)$record->publication_fee,409,'Tagihan tidak sesuai dengan pengajuan.');
   $p->update(['status'=>'paid','paid_at'=>now(),'provider_payload'=>['mode'=>'demo','confirmed_by'=>$r->user()->id,'no_real_money'=>true]]);
   $record->update(['payment_status'=>'paid','status'=>'pending_review']);
   SubmissionHistory::add($type,$record->id,'pending_review',$r->user()->id,'Pembayaran diterima. Pengajuan menunggu peninjauan admin.');
  });
  return response()->json(['message'=>'Pembayaran berhasil. Pengajuan diteruskan ke admin.','status'=>'paid']);
 }
}
