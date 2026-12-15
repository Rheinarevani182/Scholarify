<?php
// New presentation database only. No DROP, TRUNCATE, or migrate:fresh.
declare(strict_types=1);
$base=dirname(__DIR__);chdir($base);
if(!file_exists($base.'/vendor/autoload.php')){fwrite(STDERR,"Dependency Laravel belum tersedia. Jalankan composer install di folder backend.\n");exit(1);}
require $base.'/vendor/autoload.php';
if(!file_exists($base.'/.env'))copy($base.'/.env.example',$base.'/.env');
Dotenv\Dotenv::createImmutable($base)->load();
function setting(string $key,$default=null){$value=$_ENV[$key]??$_SERVER[$key]??getenv($key);return $value===false?$default:$value;}
try{
 $name=setting('DB_DATABASE','');
 if($name!=='scholarify_db2')throw new RuntimeException('Setup ini khusus scholarify_db2. Atur DB_DATABASE=scholarify_db2 di backend/.env agar database lama tidak tersentuh.');
 if((setting('DB_CONNECTION','mysql'))!=='mysql')throw new RuntimeException('Gunakan DB_CONNECTION=mysql untuk pemasangan Laragon.');
 if((setting('APP_ENV','local'))!=='local')throw new RuntimeException('Dataset presentasi memerlukan APP_ENV=local.');
 $host=setting('DB_HOST','127.0.0.1');$port=(int)(setting('DB_PORT',3306));
 $db=new PDO('mysql:host='.$host.';port='.$port.';charset=utf8mb4',setting('DB_USERNAME','root'),setting('DB_PASSWORD',''),[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
 $db->exec('CREATE DATABASE IF NOT EXISTS `scholarify_db2` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
 foreach(['config:clear','route:clear','key:generate --force','migrate --force','db:seed --class=PresentationSeeder --force'] as $command){
  if($command==='key:generate --force'&&!empty(setting('APP_KEY')))continue;
  $status=0;passthru(escapeshellarg(PHP_BINARY).' '.escapeshellarg($base.'/artisan').' '.$command,$status);
  if($status!==0)throw new RuntimeException('Langkah gagal: '.$command.'. Periksa pesan di atas.');
 }
 echo "\nBERHASIL: scholarify_db2 siap digunakan.\n";
 echo "Admin: admin@scholarify.test | Password: Scholarify2026!\n";
 echo "Buka menu Tampilan & QRIS untuk mengunggah QRIS milikmu.\n";
}catch(Throwable $e){fwrite(STDERR,"\nBELUM BERHASIL: ".$e->getMessage()."\nPeriksa MySQL Laragon serta DB_HOST, DB_PORT, DB_USERNAME, dan DB_PASSWORD di backend/.env.\n");exit(1);}
