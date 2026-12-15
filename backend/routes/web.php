<?php
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use App\Http\Controllers\RegistrationController;
Route::get('/',fn()=>response()->json(['app'=>'Scholarify','status'=>'ok']));
Route::get('/media/{path}',function(string $path){
 abort_unless(preg_match('~^(posters|branding)/[a-zA-Z0-9_./-]+\.(png|jpe?g|webp)$~i',$path)&&!str_contains($path,'..'),404);
 $disk=Storage::disk('public');abort_unless($disk->exists($path),404);
 return response()->file($disk->path($path),['Cache-Control'=>'public, max-age=300']);
})->where('path','.*');
Route::get('/register/{type}/{id}',[RegistrationController::class,'show'])->whereIn('type',['competition','scholarship'])->whereNumber('id');
Route::post('/register/{type}/{id}',[RegistrationController::class,'submit'])->whereIn('type',['competition','scholarship'])->whereNumber('id')->middleware('throttle:20,1');
