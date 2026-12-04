<?php

return [
    'required'        => ':Attribute wajib diisi.',
    'string'          => ':Attribute harus berupa teks.',
    'integer'         => ':Attribute harus berupa angka bulat.',
    'email'           => ':Attribute harus berupa alamat email yang valid.',
    'unique'          => ':Attribute sudah digunakan.',
    'exists'          => ':Attribute yang dipilih tidak valid.',
    'in'              => ':Attribute yang dipilih tidak valid.',
    'date'            => ':Attribute bukan tanggal yang valid.',
    'date_format'     => ':Attribute harus berformat :format.',
    'after_or_equal'  => ':Attribute tidak boleh sebelum :date.',
    'before_or_equal' => ':Attribute tidak boleh setelah :date.',
    'image'           => ':Attribute harus berupa gambar.',
    'mimes'           => ':Attribute harus berupa file bertipe: :values.',
    'uploaded'        => ':Attribute gagal diunggah.',

    'max' => [
        'string'  => ':Attribute maksimal :max karakter.',
        'file'    => ':Attribute maksimal :max kilobyte.',
        'numeric' => ':Attribute maksimal :max.',
    ],
    'min' => [
        'string'  => ':Attribute minimal :min karakter.',
        'file'    => ':Attribute minimal :min kilobyte.',
        'numeric' => ':Attribute minimal :min.',
    ],

    'custom' => [
        'event_date' => [
            'before_or_equal' => 'Tanggal kejadian tidak boleh di masa depan.',
        ],
        'photo' => [
            'max' => 'Ukuran foto maksimal 5 MB.',
        ],
        'proof_photo' => [
            'max' => 'Ukuran foto bukti maksimal 5 MB.',
        ],
    ],

    'attributes' => [
        'name'              => 'nama',
        'nim'               => 'NIM',
        'email'             => 'email',
        'phone'             => 'nomor HP',
        'password'          => 'password',
        'type'              => 'jenis laporan',
        'description'       => 'deskripsi',
        'category_id'       => 'kategori',
        'location_id'       => 'lokasi',
        'event_date'        => 'tanggal kejadian',
        'event_time'        => 'jam kejadian',
        'photo'             => 'foto',
        'proof_description' => 'bukti kepemilikan',
        'proof_photo'       => 'foto bukti',
        'verifier_note'     => 'catatan',
        'status'            => 'status',
        'search'            => 'kata pencarian',
        'date_from'         => 'tanggal awal',
        'date_to'           => 'tanggal akhir',
    ],
];