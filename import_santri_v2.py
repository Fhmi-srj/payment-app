import openpyxl
import mysql.connector
from datetime import datetime
import random

# --- Configuration ---
EXCEL_PATH = "DATA SANTRI.xlsx"
TAHUN_AJARAN_ID = 1

DB_CONFIG = {
    "host": "127.0.0.1",
    "port": 3306,
    "user": "root",
    "password": "",
    "database": "payment_app",
}

LEMBAGA_MAP = {
    "MTS": 1,
    "MA": 2,
    "SALAF": 3,
}

YAYASAN_OPTIONS = ["Simbangkulon", "Non Simbangkulon"]

def parse_sheet_info(sheet_name):
    parts = sheet_name.split()
    if len(parts) < 3:
        return None, None, None
    
    kelas = parts[0]
    lembaga_name = parts[1].upper()
    gender_code = parts[2].upper()
    
    lembaga_id = LEMBAGA_MAP.get(lembaga_name)
    gender = "Laki-laki" if gender_code == "PA" else "Perempuan"
    
    return kelas, lembaga_id, gender

def main():
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor(dictionary=True)
    
    # 1. Truncate existing data as requested
    print("Deleting existing santri data...")
    cursor.execute("SET FOREIGN_KEY_CHECKS = 0")
    cursor.execute("TRUNCATE TABLE santris")
    cursor.execute("SET FOREIGN_KEY_CHECKS = 1")
    conn.commit()
    
    wb = openpyxl.load_workbook(EXCEL_PATH)
    total_inserted = 0
    now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
    for sheet_name in wb.sheetnames:
        kelas, lembaga_id, gender = parse_sheet_info(sheet_name)
        if not lembaga_id:
            print(f"Skipping sheet: {sheet_name} (Unknown lembaga)")
            continue
            
        print(f"Processing sheet: {sheet_name} (Kelas {kelas}, Lembaga ID {lembaga_id}, {gender})...")
        ws = wb[sheet_name]
        headers = [str(cell.value).strip().upper() if cell.value else "" for cell in ws[1]]
        
        # Header mapping
        col_map = {h: i for i, h in enumerate(headers)}
        
        for row_num, row in enumerate(ws.iter_rows(min_row=2), 2):
            vals = [cell.value for cell in row]
            if not vals or not any(vals): continue
            
            # Extract basic data
            nama = vals[col_map.get('NAMA')] if 'NAMA' in col_map else (vals[col_map.get('NAMA ')] if 'NAMA ' in col_map else None)
            if not nama: continue
            
            nis = vals[col_map.get('NIS')] if 'NIS' in col_map else (vals[col_map.get('NIS ')] if 'NIS ' in col_map else None)
            ttl = vals[col_map.get('TTL')] if 'TTL' in col_map else (vals[col_map.get('TEMPAT TANGGAL LAHIR')] if 'TEMPAT TANGGAL LAHIR' in col_map else None)
            alamat = vals[col_map.get('ALAMAT')] if 'ALAMAT' in col_map else (vals[col_map.get('ALAMAT ')] if 'ALAMAT ' in col_map else None)
            ayah = vals[col_map.get('AYAH')] if 'AYAH' in col_map else (vals[col_map.get('AYAH ')] if 'AYAH ' in col_map else None)
            ibu = vals[col_map.get('IBU')] if 'IBU' in col_map else (vals[col_map.get('IBU ')] if 'IBU ' in col_map else None)
            agama = vals[col_map.get('AGAMA')] if 'AGAMA' in col_map else (vals[col_map.get('AGAMA ')] if 'AGAMA ' in col_map else "Islam")
            no_hp = vals[col_map.get('NO HP')] if 'NO HP' in col_map else (vals[col_map.get('NO HP ')] if 'NO HP ' in col_map else None)
            tahun_masuk = vals[col_map.get('TAHUN MASUK')] if 'TAHUN MASUK' in col_map else (vals[col_map.get('TAHUN MASUK ')] if 'TAHUN MASUK ' in col_map else None)
            kerja_ayah = vals[col_map.get('KERJA AYAH')] if 'KERJA AYAH' in col_map else (vals[col_map.get('KERJA AYAH ')] if 'KERJA AYAH ' in col_map else None)
            kerja_ibu = vals[col_map.get('KERJA IBU')] if 'KERJA IBU' in col_map else (vals[col_map.get('KERJA IBU ')] if 'KERJA IBU ' in col_map else None)

            # Yayasan Logic
            if lembaga_id == 3: # SALAF
                yayasan = "Simbangkulon"
            else:
                yayasan = random.choice(YAYASAN_OPTIONS)
            
            insert_sql = """
                INSERT INTO santris (
                    tahun_ajaran_id, lembaga_id, nama, kelas, alamat, 
                    nis, ttl, jenis_kelamin, agama, no_hp, 
                    tahun_masuk, ayah, ibu, kerja_ayah, kerja_ibu,
                    yayasan, status, created_at, updated_at
                ) VALUES (
                    %s, %s, %s, %s, %s, 
                    %s, %s, %s, %s, %s, 
                    %s, %s, %s, %s, %s,
                    %s, 'AKTIF', %s, %s
                )
            """
            
            cursor.execute(insert_sql, (
                TAHUN_AJARAN_ID, lembaga_id, str(nama).strip(), str(kelas), str(alamat) if alamat else None,
                str(nis) if nis else None, str(ttl) if ttl else None, gender, str(agama) if agama else "Islam", str(no_hp) if no_hp else None,
                str(tahun_masuk) if tahun_masuk else None, str(ayah) if ayah else None, str(ibu) if ibu else None, str(kerja_ayah) if kerja_ayah else None, str(kerja_ibu) if kerja_ibu else None,
                yayasan, now, now
            ))
            total_inserted += 1
            
    conn.commit()
    print(f"\nImport finished! Total santri inserted: {total_inserted}")
    
    cursor.close()
    conn.close()

if __name__ == "__main__":
    main()
