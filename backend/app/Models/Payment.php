<?php
namespace App\Models;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
class Payment extends Model {
  protected $guarded=['id'];
  protected $casts=['provider_payload'=>'array','paid_at'=>'datetime'];
  public function user():BelongsTo{return $this->belongsTo(User::class);}
  public function competition():BelongsTo{return $this->belongsTo(Competition::class);}
  public function scholarship():BelongsTo{return $this->belongsTo(Scholarship::class);}
}
