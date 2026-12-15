<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
 public function up(): void {
  if(!Schema::hasColumn('users','role')) Schema::table('users',fn(Blueprint $t)=>$t->string('role',20)->default('user')->index());
  if(!Schema::hasTable('personal_access_tokens')) Schema::create('personal_access_tokens',function(Blueprint $t){
   $t->id();$t->morphs('tokenable');$t->text('name');$t->string('token',64)->unique();$t->text('abilities')->nullable();$t->timestamp('last_used_at')->nullable();$t->timestamp('expires_at')->nullable()->index();$t->timestamps();
  });
  if(!Schema::hasTable('organizer_profiles')) Schema::create('organizer_profiles',function(Blueprint $t){
   $t->id();$t->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();$t->string('organization_name');$t->string('contact_phone',35);$t->string('website')->nullable();$t->text('description')->nullable();$t->string('status',20)->default('pending')->index();$t->text('review_note')->nullable();$t->timestamps();
  });
  foreach(['competitions','scholarships'] as $table){
   if(!Schema::hasTable($table)) Schema::create($table,function(Blueprint $t)use($table){
    $t->id();$t->foreignId('user_id')->nullable()->constrained()->nullOnDelete();$t->foreignId('organizer_profile_id')->nullable()->constrained()->nullOnDelete();
    $t->string('title');$t->string('category',80)->default($table==='scholarships'?'Beasiswa':'Akademik & Ilmiah');$t->string('geographic_level',30)->default('national');$t->string('audience',35)->default('umum');$t->string('mode',20)->default('online');$t->string('participation_fee',20)->default('free');$t->unsignedInteger('participant_fee_amount')->nullable();
    $t->text('description');$t->string('registration_url',2048);$t->string('poster_path')->nullable();$t->string('poster_external_url',2048)->nullable();$t->string('source_url',2048)->nullable();$t->timestamp('source_verified_at')->nullable();$t->date('deadline');$t->string('status',30)->default('awaiting_payment')->index();$t->string('payment_status',20)->default('unpaid');$t->unsignedInteger('publication_fee')->default(0);$t->text('review_note')->nullable();$t->boolean('featured')->default(false);$t->boolean('is_demo')->default(false);
    if($table==='competitions'){$t->string('organizer_name');$t->date('starts_at')->nullable();$t->string('prize')->nullable();}
    else{$t->string('provider');$t->string('level',40)->default('S1');$t->string('location_type',30)->default('domestic');$t->string('benefit')->nullable();$t->boolean('published')->default(false);}
    $t->timestamps();$t->index(['status','deadline']);
   });
   if(!Schema::hasColumn($table,'registration_mode'))Schema::table($table,fn(Blueprint $t)=>$t->string('registration_mode',20)->default('external'));
  }
  if(!Schema::hasTable('payments'))Schema::create('payments',function(Blueprint $t){
   $t->id();$t->foreignId('user_id')->constrained()->cascadeOnDelete();$t->foreignId('competition_id')->nullable()->unique()->constrained()->cascadeOnDelete();$t->foreignId('scholarship_id')->nullable()->unique()->constrained()->cascadeOnDelete();$t->string('order_id')->unique();$t->unsignedInteger('amount');$t->string('status',30)->default('pending');$t->string('provider',30)->default('internal_simulator');$t->text('checkout_url')->nullable();$t->json('provider_payload')->nullable();$t->timestamp('paid_at')->nullable();$t->timestamps();
  });
  if(!Schema::hasTable('bookmarks'))Schema::create('bookmarks',function(Blueprint $t){$t->id();$t->foreignId('user_id')->constrained()->cascadeOnDelete();$t->string('item_type',20);$t->unsignedBigInteger('item_id');$t->timestamps();$t->unique(['user_id','item_type','item_id']);});
  if(!Schema::hasTable('reports'))Schema::create('reports',function(Blueprint $t){
   $t->id();$t->foreignId('user_id')->nullable()->constrained()->nullOnDelete();$t->foreignId('competition_id')->nullable()->constrained()->cascadeOnDelete();$t->string('reason',100);$t->text('details')->nullable();$t->string('status',20)->default('open')->index();$t->timestamps();
  });
  // Old databases used a mandatory competition_id; allow a scholarship instead.
  Schema::table('reports',fn(Blueprint $t)=>$t->unsignedBigInteger('competition_id')->nullable()->change());
  if(!Schema::hasColumn('reports','scholarship_id'))Schema::table('reports',fn(Blueprint $t)=>$t->foreignId('scholarship_id')->nullable()->constrained()->cascadeOnDelete());
  if(!Schema::hasColumn('reports','admin_note'))Schema::table('reports',function(Blueprint $t){$t->text('admin_note')->nullable();$t->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();$t->timestamp('resolved_at')->nullable();});
  if(!Schema::hasTable('audit_logs'))Schema::create('audit_logs',function(Blueprint $t){$t->id();$t->foreignId('user_id')->nullable()->constrained()->nullOnDelete();$t->string('action',100);$t->string('entity_type',50);$t->unsignedBigInteger('entity_id');$t->json('detail')->nullable();$t->timestamps();});
  if(!Schema::hasTable('submission_histories'))Schema::create('submission_histories',function(Blueprint $t){$t->id();$t->string('item_type',20);$t->unsignedBigInteger('item_id');$t->foreignId('actor_id')->nullable()->constrained('users')->nullOnDelete();$t->string('status',30);$t->text('note')->nullable();$t->timestamps();$t->index(['item_type','item_id']);});
  if(!Schema::hasTable('site_settings'))Schema::create('site_settings',function(Blueprint $t){$t->string('key')->primary();$t->text('value')->nullable();$t->timestamps();});
 }
 public function down():void { /* Additive upgrade; preserve user data on rollback. */ }
};
