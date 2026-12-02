#!/usr/bin/python
"""
scp wrapper — kirim file/gambar/folder (satu atau banyak, campur boleh)
ke HP Android via Termux SSH, otomatis deteksi IP gateway (hotspot HP).
"""
import subprocess
import sys
import os
import argparse
import netifaces as ni

parser = argparse.ArgumentParser(description='scp wrapper (support file & folder, banyak sekaligus)')
parser.add_argument('files', nargs='+', help='file dan/atau folder yang mau dikirim (bisa dicampur)')
parser.add_argument('-u', '--user', default='akmal', help='username SSH (default: akmal)')
parser.add_argument('-p', '--port', default='2222', help='port SSH (default: 2222)')
parser.add_argument('-d', '--dest', default='/sdcard/Computer', help='folder tujuan di HP (default: /sdcard/Computer)')
parser.add_argument('--ip', default=None, help='override IP tujuan (skip deteksi gateway otomatis)')


def get_ip_server() -> str:
    """Ambil IP gateway default (asumsi = IP HP saat konek ke hotspotnya)."""
    gateways = ni.gateways()
    if 'default' not in gateways or ni.AF_INET not in gateways['default']:
        sys.exit('[!] Tidak ditemukan default gateway. Pastikan kamu terhubung ke jaringan (mis. hotspot HP).')
    ip, _iface = gateways['default'][ni.AF_INET]
    return ip


def validate_paths(paths: list[str]) -> list[str]:
    """Pastikan semua path ada, kasih tahu kalau ada yang tidak ditemukan."""
    valid = []
    for p in paths:
        if not os.path.exists(p):
            print(f'[!] Dilewati, tidak ditemukan: {p}', file=sys.stderr)
            continue
        valid.append(p)
    if not valid:
        sys.exit('[!] Tidak ada file/folder valid untuk dikirim.')
    return valid


def scp(paths: list[str], target: str, port: str) -> subprocess.CompletedProcess:
    """
    Jalankan scp dengan -r supaya bisa handle file maupun folder,
    satu atau banyak sekaligus, dicampur pun tidak masalah.
    """
    cmd = ['scp', '-r', '-P', port, *paths, target]
    print('[*] Menjalankan:', ' '.join(cmd))
    result = subprocess.run(cmd)
    return result


def main():
    args = parser.parse_args()

    files = validate_paths(args.files)

    ip = args.ip if args.ip else get_ip_server()
    target = f'{args.user}@{ip}:{args.dest}'

    print(f'[*] Target : {target}')
    print(f'[*] Mengirim {len(files)} item:')
    for f in files:
        kind = 'folder' if os.path.isdir(f) else 'file'
        print(f'    - ({kind}) {f}')

    result = scp(files, target, args.port)

    if result.returncode == 0:
        print('[+] Selesai, semua item berhasil dikirim.')
    else:
        sys.exit(f'[!] scp gagal (exit code {result.returncode}).')


if __name__ == '__main__':
    main()
