#!/usr/bin/env python3
import subprocess
import sys
import os
import tempfile
from groq import Groq

def get_staged_diff():
    """Mengambil perubahan kode yang sudah di-stage di Git."""
    try:
        diff = subprocess.check_output(['git', 'diff', '--staged'], text=True)
        return diff.strip()
    except subprocess.CalledProcessError:
        print("❌ Error: Gagal mengambil git diff. Pastikan Anda berada di dalam repositori Git.")
        sys.exit(1)
    except FileNotFoundError:
        print("❌ Error: Git tidak ditemukan di sistem Anda.")
        sys.exit(1)

def main():
    diff = get_staged_diff()

    if not diff:
        print("⚠️ Tidak ada perubahan yang di-stage. Gunakan 'git add <file>' terlebih dahulu.")
        sys.exit(0)

    system_prompt = """
        Anda adalah asisten developer ahli yang bertugas menulis pesan Git commit.
        Aturan wajib:
        1. Gunakan standar Conventional Commits: <type>(<scope>): <subject>
        2. Tipe: feat, fix, docs, style, refactor, perf, test, build, ci, chore, revert.
        3. Tulis dalam bahasa Indonesia. Gunakan kalimat imperatif di subject (contoh: "tambah ...", bukan "menambahkan ...").
        4. Maksimal subject adalah 50 karakter.
        5. Jika butuh body commit, pisahkan dengan satu baris kosong. Tulis body dengan SANGAT ringkas, maksimal 2-3 poin atau satu kalimat singkat.
        6. DILARANG KERAS memberikan tag <think>, penjelasan, basa-basi, atau teks markdown (seperti ```). Cukup keluarkan teks mentah pesan commit-nya saja.
        7. Jangan menabhakn hal lain selain pesan commit
    """
    user_prompt = f"Buatkan pesan commit berdasarkan `git diff` berikut:\n\n{diff}"

    client = Groq()

    print("⏳ Menghasilkan pesan commit...\n")
    print("--------------------------------------------------")

    generated_message = ""

    try:
        completion = client.chat.completions.create(
            model="openai/gpt-oss-120b",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            temperature=0.3,
            max_completion_tokens=2048,
            top_p=0.95,
            stream=True,
        )

        # Menampilkan output secara live dan menyimpannya ke variabel
        for chunk in completion:
            text = chunk.choices[0].delta.content or ""
            print(text, end="", flush=True)
            generated_message += text

        print("\n--------------------------------------------------")

    except Exception as e:
        print(f"\n❌ Terjadi kesalahan saat memanggil API Groq: {e}")
        sys.exit(1)

    # Meminta konfirmasi dari pengguna
    print("\nApa yang ingin Anda lakukan dengan pesan commit ini?")
    choice = input("[y] Gunakan langsung | [e] Edit di editor | [n] Batal : ").strip().lower()

    if choice == 'y':
        # Langsung commit dengan pesan yang dihasilkan
        subprocess.run(['git', 'commit', '-m', generated_message])
        print("✅ Berhasil melakukan commit!")

    elif choice == 'e':
        # Simpan pesan ke file sementara
        with tempfile.NamedTemporaryFile(mode='w', delete=False, suffix=".txt") as temp_file:
            temp_file.write(generated_message)
            temp_file_path = temp_file.name

        # Jalankan git commit dengan mode edit menggunakan file sementara
        # Ini akan otomatis membuka editor bawaanmu (misal: Neovim)
        try:
            subprocess.run(['git', 'commit', '-e', '-F', temp_file_path])
        finally:
            # Pastikan file sementara dihapus setelah selesai
            os.remove(temp_file_path)

    else:
        print("❌ Commit dibatalkan.")

if __name__ == "__main__":
    main()
