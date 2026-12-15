<?php
namespace App\Console\Commands;

use App\Models\{Competition, Scholarship, User};
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * Optional, idempotent 5-item editorial import from official source pages.
 * Links and deadlines checked 2026-12-02; admin must revalidate periodically.
 */
class ImportOfficialOpportunities extends Command
{
    protected $signature = 'scholarify:import-official {--yes : Konfirmasi proses import tanpa prompt}';
    protected $description = 'Import 5 informasi resmi yang dicek 2 Des 2026 (opsional, tanpa reset DB)';

    public function handle(): int
    {
        if(config('scholarify.payment_mode')==='demo'){
            $this->error('Versi presentasi menggunakan data rekaan. Gunakan php artisan db:seed --class=PresentationSeeder.');
            return self::FAILURE;
        }
        foreach (['users','competitions','scholarships'] as $table) {
            if (!Schema::hasTable($table) || !Schema::hasColumn($table,'source_url')) {
                $this->error('Skema v2 belum siap. Jalankan installer + migration aman terlebih dahulu.');
                return self::FAILURE;
            }
        }
        if (!$this->option('yes') && !$this->confirm('Tambahkan maksimal 3 lomba dan 2 beasiswa resmi (tidak menghapus data lama)?',false)) {
            $this->line('Tidak ada perubahan.'); return self::SUCCESS;
        }
        // Non-admin and non-usable random credential; this is editorial attribution only.
        $editor = User::firstOrCreate(['email'=>'editorial@scholarify.test'], [
            'name'=>'Kurasi Scholarify', 'password'=>Hash::make(Str::random(64)),
        ]);
        $checked='2026-12-02 00:00:00';
        $competitions=[
          [
           'title'=>'CIE Global Student Challenge 2027',
           'category'=>'IT & Teknologi','geographic_level'=>'international','audience'=>'mahasiswa','mode'=>'online','participation_fee'=>'free',
           'organizer_name'=>'International Commission on Illumination (CIE)',
           'description'=>'Tantangan internasional mahasiswa S1, S2, dan doktoral berupa video 1-3 menit tentang AI Visualisation for Light and Lighting. Portal kirim karya dibuka 5 Januari 2027. Tenggat 15 Maret 2027 (CET). Periksa ketentuan di situs resmi.',
           'registration_url'=>'https://www.cie.co.at/news/cie-global-student-challenge-2027',
           'source_url'=>'https://www.cie.co.at/news/cie-global-student-challenge-2027',
           'deadline'=>'2027-03-15','prize'=>'Gold, Silver, Bronze dan sertifikat',
          ],
          [
           'title'=>'Thailand International Science Olympiad 2027',
           'category'=>'Akademik & Ilmiah','geographic_level'=>'international','audience'=>'umum','mode'=>'hybrid','participation_fee'=>'paid',
           'organizer_name'=>'IYORA',
           'description'=>'International Science Olympiad 2027, penyelenggara IYORA. Pendaftaran menurut laman resmi tutup 6 Desember 2026. Terdapat pilihan partisipasi dan tarif berbeda. Periksa kategori, biaya, jadwal, dan persyaratan resmi sebelum mendaftar.',
           'registration_url'=>'https://tiso.iyora.or.id/',
           'source_url'=>'https://tiso.iyora.or.id/',
           'deadline'=>'2026-12-06','prize'=>'Medali/sertifikat menurut kategori',
          ],
          [
           'title'=>'International AI Startup Challenge 2026-2027',
           'category'=>'IT & Teknologi','geographic_level'=>'international','audience'=>'pelajar','mode'=>'online','participation_fee'=>'free',
           'organizer_name'=>'International AI Startup Challenge',
           'description'=>'Kompetisi startup AI daring untuk pelajar usia 13-18 tahun. Pendaftaran tutup 15 Desember 2026, submission karya tutup 20 Desember 2026. Pelajari ketentuan dan jadwal resminya.',
           'registration_url'=>'https://www.joiniasc.org/',
           'source_url'=>'https://www.joiniasc.org/',
           'deadline'=>'2026-12-15','prize'=>'Penghargaan menurut penyelenggara',
          ],
        ];
        $scholarships=[
          [
           'title'=>'Beasiswa 1000 Anak Negeri Nusa Putra 2027/2028',
           'provider'=>'Universitas Nusa Putra','level'=>'S1','location_type'=>'domestic',
           'description'=>'Program Beasiswa 1000 Anak Negeri Universitas Nusa Putra untuk tahun akademik 2027/2028. Pendaftaran resmi 9 November-14 Desember 2026. Cek persyaratan sembilan kategori pada pengumuman resmi universitas.',
           'benefit'=>'Pembebasan biaya kuliah hingga delapan semester sesuai ketentuan',
           'deadline'=>'2026-12-14',
           'registration_url'=>'https://media.nusaputra.ac.id/news/nusa-putra-university-reopens-1000-anak-negeri-scholarship-for-20272028-academic-year',
           'source_url'=>'https://media.nusaputra.ac.id/news/nusa-putra-university-reopens-1000-anak-negeri-scholarship-for-20272028-academic-year',
           'geographic_level'=>'national','audience'=>'pelajar',
          ],
          [
           'title'=>'Think Big Scholarships 2027 - University of Bristol',
           'provider'=>'University of Bristol','level'=>'S1 / S2','location_type'=>'international',
           'description'=>'Beasiswa Think Big 2027 untuk calon mahasiswa internasional yang memenuhi syarat pada University of Bristol. Pendaftaran resmi ditutup 19 Maret 2027 pukul 13.00 waktu Inggris. Cek persyaratan di halaman universitas.',
           'benefit'=>'Bantuan biaya kuliah menurut jenjang dan ketentuan',
           'deadline'=>'2027-03-19',
           'registration_url'=>'https://www.bristol.ac.uk/students/support/finances/scholarships/think-big-scholarships/',
           'source_url'=>'https://www.bristol.ac.uk/students/support/finances/scholarships/think-big-scholarships/',
           'geographic_level'=>'international','audience'=>'mahasiswa',
          ],
        ];
        $added=0;
        foreach($competitions as $row){
          $record=Competition::firstOrCreate(['source_url'=>$row['source_url']],$row+[
            'user_id'=>$editor->id,'publication_fee'=>0,'payment_status'=>'not_required','status'=>'approved',
            'source_verified_at'=>$checked,'featured'=>true,'is_demo'=>false,
          ]);
          if($record->wasRecentlyCreated)$added++;
        }
        foreach($scholarships as $row){
          $record=Scholarship::firstOrCreate(['source_url'=>$row['source_url']],$row+[
            'user_id'=>$editor->id,'category'=>'Beasiswa','mode'=>'online','participation_fee'=>'free',
            'status'=>'approved','published'=>true,'payment_status'=>'not_required','publication_fee'=>0,
            'source_verified_at'=>$checked,'featured'=>true,'is_demo'=>false,
          ]);
          if($record->wasRecentlyCreated)$added++;
        }
        $this->info("Selesai. Data baru: {$added}. Baris duplikat berdasarkan URL sumber dilewati.");
        $this->warn('Data dicek 2 Des 2026. Jangan menganggap pendaftaran selalu aktif; periksa ulang situs resmi.');
        return self::SUCCESS;
    }
}
