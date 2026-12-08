<?php
namespace App\Console\Commands;
use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
class CreateAdmin extends Command
{
    protected $signature = 'scholarify:admin {email?}';
    protected $description = 'Create an admin account securely (no default password)';
    public function handle(): int
    {
        $email = strtolower(trim($this->argument('email') ?: $this->ask('Email admin')));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) { $this->error('Email tidak valid.'); return self::FAILURE; }
        $name = trim($this->ask('Nama admin', 'Scholarify Admin'));
        $password = (string) $this->secret('Password baru (minimal 12 karakter)');
        if (strlen($password) < 12) { $this->error('Password minimal 12 karakter.'); return self::FAILURE; }
        $user = User::firstOrNew(['email' => $email]);
        $user->name = $name;
        $user->password = Hash::make($password);
        $user->role = 'admin';
        $user->save();
        $this->info('Akun admin berhasil disimpan.');
        return self::SUCCESS;
    }
}
