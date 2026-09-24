@php
    $__pengaturan   = \App\Models\PengaturanTampilan::current();
    $__logoUrl      = $__pengaturan->logo_url;
    $__namaSistem   = $__pengaturan->nama_sistem_tampil;
    $__namaInstansi = $__pengaturan->nama_instansi_tampil;
@endphp
<!DOCTYPE html>
<html lang="id" class="h-full">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Masuk - {{ $__namaSistem }} {{ $__namaInstansi }}</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="h-full antialiased">

    <div class="min-h-screen lg:flex">
        {{-- Panel kiri: identitas sistem --}}
        <div class="relative hidden lg:flex lg:w-1/2 flex-col justify-between p-12 overflow-hidden bg-gradient-to-br from-brand-700 via-blue-600 to-teal-500">
            <div class="absolute inset-0 bg-black/5 pointer-events-none"></div>

            {{-- Brand --}}
            <div class="relative flex items-center gap-3">
                @if ($__logoUrl)
                    <img src="{{ $__logoUrl }}" alt="Logo {{ $__namaSistem }}"
                         class="w-12 h-12 rounded-2xl bg-white/10 object-contain p-1.5 shadow-lg">
                @else
                    <div class="w-12 h-12 rounded-2xl bg-white/15 flex items-center justify-center shadow-lg">
                        <i class="bi bi-shield-check text-white text-2xl"></i>
                    </div>
                @endif
                <div>
                    <p class="text-white font-bold leading-tight">{{ $__namaInstansi }}</p>
                    <p class="text-white/70 text-sm leading-tight">Panel Petugas</p>
                </div>
            </div>

            {{-- Judul --}}
            <div class="relative">
                <h1 class="text-4xl font-extrabold text-white tracking-tight leading-tight">
                    {{ $__namaSistem }}
                </h1>
                <p class="mt-4 text-white/80 text-base leading-relaxed max-w-md">
                    Kelola data kependudukan, wilayah, dan pengguna sistem secara terpusat dan aman untuk mendukung pelayanan {{ $__namaInstansi }}.
                </p>
            </div>

            {{-- Footer --}}
            <p class="relative text-white/60 text-xs">
                &copy; {{ now()->year }} {{ $__namaInstansi }}
            </p>
        </div>

        {{-- Panel kanan: form login --}}
        <div class="flex flex-1 items-center justify-center bg-gray-50 p-4 py-12">
            <div class="w-full max-w-md">

                {{-- Logo untuk tampilan mobile (panel kiri disembunyikan) --}}
                <div class="flex flex-col items-center mb-6 lg:hidden">
                    @if ($__logoUrl)
                        <img src="{{ $__logoUrl }}" alt="Logo {{ $__namaSistem }}"
                             class="w-14 h-14 object-contain mb-3">
                    @else
                        <div class="w-14 h-14 bg-brand-700 rounded-2xl flex items-center justify-center mb-3 shadow-lg">
                            <i class="bi bi-shield-check text-white text-2xl"></i>
                        </div>
                    @endif
                    <p class="font-bold text-gray-900">{{ $__namaSistem }}</p>
                    <p class="text-xs text-gray-500">{{ $__namaInstansi }}</p>
                </div>

                <div class="card p-8">
                    <div class="text-center mb-6">
                        <h2 class="text-2xl font-bold text-gray-900 tracking-tight">Login Petugas</h2>
                        <p class="text-sm text-gray-500 mt-1">Masuk untuk mengelola {{ $__namaSistem }}</p>
                    </div>

                    {{-- Session errors --}}
                    @if($errors->any())
                        <div class="alert-error mb-4">
                            <p class="font-medium">Login gagal:</p>
                            <ul class="mt-1 list-disc list-inside text-xs">
                                @foreach($errors->all() as $error)
                                    <li>{{ $error }}</li>
                                @endforeach
                            </ul>
                        </div>
                    @endif

                    <form method="POST" action="{{ route('login') }}" class="space-y-5">
                        @csrf

                        <div>
                            <label for="email" class="form-label">Email</label>
                            <input
                                id="email"
                                type="email"
                                name="email"
                                value="{{ old('email') }}"
                                required
                                autofocus
                                autocomplete="username"
                                placeholder="nama@instansi.go.id"
                                class="form-input @error('email') border-red-400 @enderror"
                            >
                            @error('email')
                                <p class="mt-1 text-xs text-red-600">{{ $message }}</p>
                            @enderror
                        </div>

                        <div>
                            <label for="password" class="form-label">Kata Sandi</label>
                            <div x-data="{ show: false }" class="relative">
                                <input
                                    id="password"
                                    :type="show ? 'text' : 'password'"
                                    name="password"
                                    required
                                    autocomplete="current-password"
                                    class="form-input pr-10"
                                >
                                <button type="button"
                                        @click="show = !show"
                                        class="absolute inset-y-0 right-0 px-3 text-gray-400 hover:text-gray-600">
                                    <i class="bi" :class="show ? 'bi-eye-slash' : 'bi-eye'"></i>
                                </button>
                            </div>
                            @error('password')
                                <p class="mt-1 text-xs text-red-600">{{ $message }}</p>
                            @enderror
                        </div>

                        <div class="flex items-center gap-2">
                            <input id="remember" type="checkbox" name="remember" class="w-4 h-4 rounded border-gray-300 text-brand-600">
                            <label for="remember" class="text-sm text-gray-600">Ingat saya</label>
                        </div>

                        <button type="submit" class="btn-primary w-full justify-center py-2.5">
                            <i class="bi bi-box-arrow-in-right"></i>
                            Login
                        </button>
                    </form>
                </div>

                <div class="text-center mt-4">
                    <a href="{{ route('dashboard.publik') }}" class="text-xs text-brand-600 hover:underline">
                        <i class="bi bi-arrow-left me-1"></i>Kembali ke Dashboard Publik
                    </a>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
