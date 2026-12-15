<?php
namespace Database\Seeders;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Models\{User,OrganizerProfile,Competition,Scholarship,Payment};
use App\Services\SubmissionHistory;
class PresentationSeeder extends Seeder {
 public function run():void {
  if(!app()->environment(['local','testing']))throw new \RuntimeException('Dataset presentasi hanya untuk lingkungan local/testing.');
  DB::transaction(function(){
   $admin=User::firstOrCreate(['email'=>'admin@scholarify.test'],['name'=>'Rheina','password'=>'Scholarify2026!']);$admin->forceFill(['role'=>'admin'])->save();
   $owner=User::firstOrCreate(['email'=>'penyelenggara@scholarify.test'],['name'=>'Nara Putri','password'=>'Scholarify2026!']);$owner->forceFill(['role'=>'organizer'])->save();
   User::firstOrCreate(['email'=>'pengguna@scholarify.test'],['name'=>'Arga Pratama','password'=>'Scholarify2026!']);
   $profile=OrganizerProfile::firstOrCreate(['user_id'=>$owner->id],['organization_name'=>'Ruang Karya Nusantara','contact_phone'=>'080000000000','website'=>null,'description'=>'Komunitas pembelajaran, pengembangan ide digital, dan kreativitas generasi muda.','status'=>'approved','review_note'=>'Identitas dan kontak penyelenggara telah ditinjau oleh admin.']);
   $base=['user_id'=>$owner->id,'organizer_profile_id'=>$profile->id,'geographic_level'=>'national','audience'=>'mahasiswa','mode'=>'online','participation_fee'=>'free','registration_url'=>'https://example.invalid/registration','registration_mode'=>'internal','status'=>'approved','payment_status'=>'paid','publication_fee'=>10000,'is_demo'=>true];
   $entries=[
    ['title'=>'Inovasi Muda — Kompetisi Ide Digital 2027','organizer_name'=>'Ruang Karya Nusantara','category'=>'IT & Teknologi','deadline'=>'2027-01-20','starts_at'=>'2027-01-27','prize'=>'Total hadiah Rp15.000.000 dan sertifikat','poster_path'=>'posters/poster-inovasi.png','description'=>"Tuangkan ide digital yang menjawab masalah di sekitarmu. Inovasi Muda terbuka untuk mahasiswa aktif dari berbagai program studi.\n\nPersyaratan:\n• Tim terdiri dari 2–3 mahasiswa.\n• Proposal berisi masalah, solusi, target pengguna, dan rancangan awal produk.\n• Karya orisinal dan belum memenangkan kompetisi lain.\n\nTahapan: pendaftaran, pengumpulan proposal, seleksi, dan presentasi final secara daring. Pendaftaran gratis."],
    ['title'=>'Ruang Visual — Lomba Desain Poster 2027','organizer_name'=>'Studio Kreasi Bersama','category'=>'Seni & Kreatif','geographic_level'=>'province','audience'=>'umum','publication_fee'=>5000,'deadline'=>'2027-01-28','starts_at'=>'2027-02-04','prize'=>'Total hadiah Rp7.500.000 dan sertifikat','poster_path'=>'posters/poster-desain.png','description'=>"Sampaikan gagasan melalui poster bertema kota yang lebih ramah dan berkelanjutan. Ruang Visual terbuka untuk pelajar dan masyarakat umum.\n\nKetentuan karya:\n• Poster digital berukuran A3, format JPG atau PNG.\n• Karya orisinal, tidak mengandung ujaran kebencian, dan tidak melanggar hak cipta.\n• Setiap peserta dapat mengirim satu karya beserta narasi singkat.\n\nPenilaian meliputi konsep, komposisi, tipografi, dan kekuatan pesan. Pendaftaran gratis."],
   ];
   foreach($entries as $entry)$this->entry(Competition::class,'competition',$entry+$base,$admin->id);
   $scholarships=[
    ['title'=>'Beasiswa Cakrawala 2027','provider'=>'Yayasan Cakrawala Asa','level'=>'S1','location_type'=>'domestic','deadline'=>'2027-02-15','benefit'=>'Bantuan UKT hingga Rp8.000.000 per semester dan mentoring','poster_path'=>'posters/poster-cakrawala.png','description'=>"Program dukungan pendidikan untuk mahasiswa S1 yang memiliki semangat belajar dan kontribusi sosial.\n\nPersyaratan:\n• Mahasiswa aktif semester 2–6.\n• IPK minimal 3,00.\n• Menyiapkan transkrip, esai motivasi, dan rencana pengembangan diri.\n\nPenerima memperoleh bantuan UKT serta pendampingan akademik dan karier. Seleksi melalui administrasi, penilaian esai, dan wawancara daring."],
    ['title'=>'Global Horizon Scholarship 2027','provider'=>'Meridian Learning Collective','level'=>'S1 / S2','location_type'=>'international','geographic_level'=>'international','publication_fee'=>15000,'deadline'=>'2027-02-28','benefit'=>'Learning grant, pertukaran pembelajaran, dan global mentorship','poster_path'=>'posters/poster-global.png','description'=>"Global Horizon mempertemukan mahasiswa dengan pengalaman pembelajaran lintas negara dan pendampingan mentor internasional.\n\nPersyaratan:\n• Mahasiswa aktif S1 atau S2.\n• Mampu berkomunikasi dalam bahasa Inggris.\n• Mengirim CV, esai motivasi, dan proposal proyek berdampak.\n\nDukungan mencakup learning grant dan sesi mentoring. Tahapan seleksi terdiri dari penilaian dokumen dan wawancara secara daring."],
   ];
   foreach($scholarships as $entry)$this->entry(Scholarship::class,'scholarship',$entry+['published'=>true,'category'=>'Beasiswa']+$base,$admin->id);
   // Ready-to-present payment and rejection flows, separate from the public catalog.
   $draft=Competition::firstOrCreate(['title'=>'Inovasi Muda — Pengajuan Publikasi'],array_replace($base,$entries[0],['title'=>'Inovasi Muda — Pengajuan Publikasi','status'=>'awaiting_payment','payment_status'=>'unpaid']));
   if(!DB::table('submission_histories')->where('item_type','competition')->where('item_id',$draft->id)->exists())SubmissionHistory::add('competition',$draft->id,'awaiting_payment',$owner->id,'Pengajuan disimpan. Lanjutkan pembayaran biaya publikasi.');
   $rejected=Competition::firstOrCreate(['title'=>'Ruang Visual — Pengajuan Perbaikan'],array_replace($base,$entries[1],['title'=>'Ruang Visual — Pengajuan Perbaikan','status'=>'rejected','payment_status'=>'paid','review_note'=>'Lengkapi ketentuan ukuran karya, kriteria penilaian, dan jadwal pengumuman pemenang.']));
   Payment::firstOrCreate(['competition_id'=>$rejected->id],['user_id'=>$owner->id,'order_id'=>'SCH-SEED-COMPETITION-'.$rejected->id,'amount'=>$rejected->publication_fee,'status'=>'paid','provider'=>'internal_simulator','paid_at'=>now(),'provider_payload'=>['mode'=>'demo','no_real_money'=>true]]);
   if(!DB::table('submission_histories')->where('item_type','competition')->where('item_id',$rejected->id)->exists()){
    SubmissionHistory::add('competition',$rejected->id,'pending_review',$owner->id,'Pembayaran diterima. Pengajuan masuk antrean admin.');
    SubmissionHistory::add('competition',$rejected->id,'rejected',$admin->id,$rejected->review_note);
   }
  });
 }
 private function entry(string $model,string $type,array $data,int $admin):void {
  $item=$model::firstOrCreate(['title'=>$data['title']],$data);
  if(!$item->wasRecentlyCreated)return;
  Payment::create([$type.'_id'=>$item->id,'user_id'=>$item->user_id,'order_id'=>'SCH-SEED-'.strtoupper($type).'-'.$item->id,'amount'=>$item->publication_fee,'status'=>'paid','provider'=>'internal_simulator','paid_at'=>now(),'provider_payload'=>['mode'=>'demo','no_real_money'=>true]]);
  SubmissionHistory::add($type,$item->id,'pending_review',$item->user_id,'Pembayaran diterima. Pengajuan ditinjau admin.');
  SubmissionHistory::add($type,$item->id,'approved',$admin,'Informasi disetujui dan diterbitkan.');
 }
}
