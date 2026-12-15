<?php
namespace Tests\Feature;
use Tests\TestCase;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\{DB,Storage};
use Illuminate\Http\UploadedFile;
use App\Models\{User,Competition,Scholarship,Payment,OrganizerProfile};
use Laravel\Sanctum\Sanctum;
class ScholarifyWorkflowTest extends TestCase {
 use RefreshDatabase;
 protected function setUp():void {parent::setUp();config(['scholarify.payment_mode'=>'demo']);$this->seed();}
 private function loginAs(string $role='organizer'):User {
  $email=['admin'=>'admin@scholarify.test','organizer'=>'penyelenggara@scholarify.test','user'=>'pengguna@scholarify.test'][$role];$user=User::where('email',$email)->firstOrFail();Sanctum::actingAs($user);return $user;
 }
 private function draft():Competition {return Competition::where('status','awaiting_payment')->firstOrFail();}
 private function fields():array {return ['title'=>'Kompetisi Inovasi Pelajar','category'=>'IT & Teknologi','geographic_level'=>'national','audience'=>'mahasiswa','mode'=>'online','participation_fee'=>'free','description'=>'Kompetisi ide digital untuk mahasiswa dengan ketentuan karya orisinal dan seleksi proposal.','registration_mode'=>'internal','deadline'=>today()->addDays(30)->toDateString()];}
 private function png():UploadedFile{return UploadedFile::fake()->createWithContent('poster.png',base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII='));}
 public function test_public_catalog_contains_posters_and_working_local_forms_without_internal_flags():void {
  $r=$this->getJson('/api/competitions')->assertOk()->assertJsonCount(2,'data');$r->assertJsonMissingPath('data.0.is_demo');
  $item=$r->json('data.0');$this->assertStringContainsString('/media/posters/',$item['poster_url']);$this->assertStringContainsString('/register/competition/',$item['registration_url']);
  $this->get('/register/competition/'.$item['id'])->assertOk()->assertSee('Formulir pendaftaran');
  $this->getJson('/api/scholarships')->assertOk()->assertJsonCount(2,'data');
 }
 public function test_registration_does_not_grant_admin_role():void {
  $this->postJson('/api/auth/register',['name'=>'Akun Baru','email'=>'baru@example.test','password'=>'Scholarify2026!','password_confirmation'=>'Scholarify2026!','role'=>'admin'])->assertCreated()->assertJsonPath('user.role','user');
 }
 public function test_regular_user_cannot_open_admin_or_publish():void {
  $this->loginAs('user');$this->getJson('/api/admin/users')->assertForbidden();$this->postJson('/api/organizer/competitions',$this->fields())->assertForbidden();$this->postJson('/api/admin/appearance',[])->assertForbidden();
 }
 public function test_organizer_identity_review_unlocks_publishing():void {
  $user=$this->loginAs('user');$this->postJson('/api/organizer/apply',['organization_name'=>'Komunitas Belajar','contact_phone'=>'080000000001','description'=>'Komunitas pelajar dan mahasiswa.'])->assertOk();
  $id=$user->organizerProfile()->first()->id;$this->loginAs('admin');$this->postJson('/api/admin/organizers/'.$id.'/review',['decision'=>'approved'])->assertOk();
  $this->assertSame('organizer',$user->fresh()->role);Sanctum::actingAs($user->fresh());$this->getJson('/api/auth/me')->assertOk()->assertJsonPath('user.organizer_profile.status','approved');$this->postJson('/api/organizer/competitions',$this->fields())->assertCreated();
 }
 public function test_submission_uses_server_price_and_is_private_until_review():void {
  $this->loginAs();$r=$this->postJson('/api/organizer/competitions',$this->fields()+['publication_fee'=>1,'status'=>'approved','payment_status'=>'paid'])->assertCreated()->assertJsonPath('data.publication_fee',10000)->assertJsonPath('data.status','awaiting_payment');
  $id=$r->json('data.id');$this->getJson('/api/competitions/'.$id)->assertNotFound();$this->assertDatabaseHas('submission_histories',['item_id'=>$id,'status'=>'awaiting_payment']);
 }
 public function test_checkout_and_confirmation_are_idempotent_and_use_paid():void {
  $this->loginAs();$id=$this->draft()->id;$p='/api/organizer/competitions/'.$id;
  $first=$this->postJson($p.'/checkout',[])->assertOk()->assertJsonPath('status','pending');
  $this->postJson($p.'/checkout',[])->assertOk()->assertJsonPath('payment_id',$first->json('payment_id'));
  $this->postJson($p.'/confirm-payment',[])->assertOk()->assertJsonPath('status','paid');$this->postJson($p.'/confirm-payment',[])->assertOk();
  $this->assertSame(1,Payment::where('competition_id',$id)->count());$this->assertDatabaseHas('competitions',['id'=>$id,'status'=>'pending_review','payment_status'=>'paid']);
  $this->assertSame(1,DB::table('submission_histories')->where('item_type','competition')->where('item_id',$id)->where('status','pending_review')->count());
  $this->getJson('/api/organizer/submissions')->assertOk()->assertJsonStructure(['data'=>[['history']]]);
 }
 public function test_another_user_cannot_pay_someone_elses_submission():void {
  $id=$this->draft()->id;$this->loginAs('user');$this->postJson('/api/organizer/competitions/'.$id.'/checkout',[])->assertForbidden();$this->postJson('/api/organizer/competitions/'.$id.'/confirm-payment',[])->assertForbidden();
 }
 public function test_confirm_requires_checkout_and_mode_is_guarded():void {
  $this->loginAs();$id=$this->draft()->id;$this->postJson('/api/organizer/competitions/'.$id.'/confirm-payment',[])->assertConflict();config(['scholarify.payment_mode'=>'live']);$this->postJson('/api/organizer/competitions/'.$id.'/checkout',[])->assertForbidden();
 }
 public function test_admin_cannot_approve_unpaid_submission():void {$this->loginAs('admin');$this->postJson('/api/admin/competitions/'.$this->draft()->id.'/review',['decision'=>'approved'])->assertConflict();}
 public function test_rejection_reason_is_kept_after_revision_and_no_second_charge():void {
  $this->loginAs();$id=$this->draft()->id;$path='/api/organizer/competitions/'.$id;$this->postJson($path.'/checkout',[])->assertOk();$this->postJson($path.'/confirm-payment',[])->assertOk();
  $this->loginAs('admin');$this->postJson('/api/admin/competitions/'.$id.'/review',['decision'=>'rejected'])->assertUnprocessable();
  $this->postJson('/api/admin/competitions/'.$id.'/review',['decision'=>'rejected','review_note'=>'Lengkapi jadwal kegiatan dan syarat peserta.'])->assertOk();
  $this->loginAs();$this->postJson($path.'/revise',$this->fields())->assertOk();$this->assertDatabaseHas('submission_histories',['item_id'=>$id,'status'=>'rejected','note'=>'Lengkapi jadwal kegiatan dan syarat peserta.']);$this->assertSame(1,Payment::where('competition_id',$id)->count());
  $this->loginAs('admin');$this->postJson('/api/admin/competitions/'.$id.'/review',['decision'=>'approved'])->assertOk();$this->getJson('/api/competitions/'.$id)->assertOk();
 }
 public function test_report_can_hide_competition_from_catalog_detail_form_and_bookmarks():void {$this->reportAndHide('competition');}
 public function test_report_can_hide_scholarship_from_catalog_detail_form_and_bookmarks():void {$this->reportAndHide('scholarship');}
 private function reportAndHide(string $type):void {
  $item=($type==='competition'?Competition::class:Scholarship::class)::where('status','approved')->firstOrFail();$plural=$type==='competition'?'competitions':'scholarships';
  $this->loginAs('user');$this->postJson('/api/bookmarks/toggle',['item_type'=>$type,'item_id'=>$item->id])->assertOk();
  $report=$this->postJson('/api/reports',['item_type'=>$type,'item_id'=>$item->id,'reason'=>'Dugaan penipuan','details'=>'Ada permintaan transfer ke rekening pribadi yang tidak sesuai informasi.'])->assertCreated();
  $this->loginAs('admin');$this->getJson('/api/admin/reports')->assertOk()->assertJsonPath('data.0.title',$item->title);
  $this->postJson('/api/admin/reports/'.$report->json('id').'/review',['decision'=>'hide','admin_note'=>'Informasi disembunyikan setelah pemeriksaan.'])->assertOk();
  $this->getJson('/api/'.$plural.'/'.$item->id)->assertNotFound();$this->get('/register/'.$type.'/'.$item->id)->assertNotFound();
  $this->assertFalse(collect($this->getJson('/api/'.$plural)->json('data'))->contains('id',$item->id));$this->loginAs('user');$this->getJson('/api/bookmarks')->assertJsonCount(0,'data');$this->getJson('/api/reports/mine')->assertJsonPath('data.0.status','resolved');
 }
 public function test_duplicate_reports_do_not_duplicate_rows_and_reports_are_private():void {
  $this->loginAs('user');$payload=['item_type'=>'competition','item_id'=>Competition::where('status','approved')->first()->id,'reason'=>'Tautan bermasalah','details'=>'Tautan pendaftaran tidak mengarah pada formulir yang sesuai.'];
  $this->postJson('/api/reports',$payload)->assertCreated();$this->postJson('/api/reports',$payload)->assertOk();$this->assertDatabaseCount('reports',1);$this->loginAs();$this->getJson('/api/reports/mine')->assertJsonCount(0,'data');
 }
 public function test_report_review_requires_admin_and_reason():void {
  $this->loginAs('user');$this->postJson('/api/admin/reports/1/review',['decision'=>'hide','admin_note'=>'Catatan'])->assertForbidden();$this->loginAs('admin');$this->postJson('/api/admin/reports/1/review',['decision'=>'hide'])->assertUnprocessable();
 }
 public function test_admin_can_upload_banners_qris_and_posters_shared_with_users():void {
  Storage::fake('public');$this->loginAs('admin');
  $r=$this->post('/api/admin/appearance',['competition_banner'=>$this->png(),'scholarship_banner'=>$this->png(),'qris'=>$this->png(),'merchant_name'=>'Scholarify Kafi'],['Accept'=>'application/json'])->assertOk();
  $this->getJson('/api/appearance')->assertOk()->assertJsonPath('data.merchant_name','Scholarify Kafi');$this->assertNotNull($r->json('data.qris_url'));
  $item=Competition::where('status','approved')->first();$fields=$item->toArray();$fields['poster']=$this->png();
  $r=$this->post('/api/admin/competitions/'.$item->id.'/update',$fields,['Accept'=>'application/json'])->assertOk();
  $this->getJson('/api/competitions/'.$item->id)->assertJsonPath('data.poster_url',$r->json('data.poster_url'));
  $this->get('/media/'.$item->fresh()->poster_path,['Origin'=>'http://localhost:5173'])->assertOk()->assertHeader('Access-Control-Allow-Origin','*');
 }
 public function test_local_registration_validates_and_returns_receipt():void {
  $item=Competition::where('status','approved')->first();$path='/register/competition/'.$item->id;
  $this->post($path,[])->assertSessionHasErrors(['name','email','institution','agreement']);
  $this->post($path,['name'=>'Peserta Presentasi','email'=>'peserta@example.test','institution'=>'Kampus Nusantara','agreement'=>1])->assertOk()->assertSee('Formulir berhasil dikirim')->assertSee('REG-');
 }
 public function test_payment_status_migration_normalizes_old_records():void {
  $p=Payment::first();$p->update(['status'=>'demo_paid']);Competition::whereKey($p->competition_id)->update(['payment_status'=>'demo_paid']);
  $migration=require database_path('migrations/2026_12_14_000002_normalize_payment_status.php');$migration->up();
  $this->assertSame('paid',$p->fresh()->status);$this->assertDatabaseHas('competitions',['id'=>$p->competition_id,'payment_status'=>'paid']);
 }
 public function test_dashboard_summarizes_payments_and_moderation():void {$this->loginAs('admin');$this->getJson('/api/admin/overview')->assertOk()->assertJsonPath('stats.paid_payments',5);}
}
