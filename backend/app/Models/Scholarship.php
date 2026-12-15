<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
class Scholarship extends Model {
    protected $guarded=['id'];
    protected $casts=['deadline'=>'date:Y-m-d','published'=>'boolean','featured'=>'boolean','is_demo'=>'boolean','source_verified_at'=>'datetime'];
    protected $appends=['poster_url'];
    protected $hidden=['is_demo'];
    public function getPosterUrlAttribute():?string {return $this->poster_path?url('/media/'.$this->poster_path):$this->poster_external_url;}
    public function getRegistrationUrlAttribute($value):string {return $this->registration_mode==='internal'?url('/register/scholarship/'.$this->id):(string)$value;}

    public function user():BelongsTo{return $this->belongsTo(User::class);}
    public function organizerProfile():BelongsTo{return $this->belongsTo(OrganizerProfile::class);}
}
