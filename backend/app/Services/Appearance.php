<?php
namespace App\Services;
use Illuminate\Support\Facades\DB;
class Appearance {
 public static function get(string $key,?string $default=null):?string {return DB::table('site_settings')->where('key',$key)->value('value')??$default;}
 public static function media(?string $path):?string {return $path?url('/media/'.$path):null;}
 public static function all():array {return [
  'competition_banner_url'=>self::media(self::get('competition_banner','branding/banner-lomba.png')),
  'scholarship_banner_url'=>self::media(self::get('scholarship_banner','branding/banner-beasiswa.png')),
  'qris_url'=>self::media(self::get('qris')),
  'merchant_name'=>self::get('merchant_name','Scholarify'),
 ];}
}
