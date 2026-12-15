#!/bin/bash
# ============================================================
# DE | Project 01 - Level 1 : Linux CMD Project (TMDB movies)
# Cach chay:  bash TranDucChung_K29_LV1_project_01.sh
# ============================================================
export LC_ALL=C
T=$'\t'
URL="https://raw.githubusercontent.com/yinghaoz1/tmdb-movie-dataset-analysis/master/tmdb-movies.csv"
mkdir -p output

# ---------- Buoc 0: Lay du lieu + lam sach ----------
[ -f tmdb-movies.csv ] || curl -sL -o tmdb-movies.csv "$URL"

# CSV co dau phay / ngoac kep / xuong dong trong o -> doi sang TSV sach, bo dong trung
tr -d '\r' < tmdb-movies.csv | tr '\t' ' ' | awk '
{
  rec = (pending == "") ? $0 : pending " " $0
  tmp = rec; nq = gsub(/"/, "", tmp)
  if (nq % 2 == 1) { pending = rec; next }
  pending = ""; out = ""; field = ""; inq = 0; L = length(rec)
  for (i = 1; i <= L; i++) {
    c = substr(rec, i, 1)
    if (inq) {
      if (c == "\"") { if (substr(rec, i+1, 1) == "\"") { field = field "\""; i++ } else inq = 0 }
      else field = field c
    } else if (c == "\"") inq = 1
    else if (c == ",") { out = out field "\t"; field = "" }
    else field = field c
  }
  print out field
}' | awk '!seen[$0]++' > movies.tsv

echo "== Kiem tra lam sach (so dong / so cot):"
awk -F'\t' '{print NF}' movies.tsv | sort | uniq -c
# Cot: 4 budget | 5 revenue | 6 title | 7 cast | 9 director | 14 genres | 16 release_date | 18 vote_average | 19 release_year

# ---------- Cau 1: Sap xep theo ngay phat hanh giam dan ----------
{ head -1 movies.tsv
  tail -n +2 movies.tsv | awk -F'\t' '{split($16,d,"/"); printf "%04d-%02d-%02d\t%s\n",$19,d[1],d[2],$0}' | sort -t"$T" -k1,1r | cut -f2-
} > output/cau1_sap_xep_ngay_giam_dan.tsv
echo "== Cau 1: da luu output/cau1_sap_xep_ngay_giam_dan.tsv"

# ---------- Cau 2: Phim co diem trung binh > 7.5 ----------
awk -F'\t' 'NR==1 || $18+0 > 7.5' movies.tsv > output/cau2_diem_tren_7_5.tsv
echo "== Cau 2: $(( $(wc -l < output/cau2_diem_tren_7_5.tsv) - 1 )) phim, da luu output/cau2_diem_tren_7_5.tsv"

# ---------- Cau 3: Doanh thu cao nhat / thap nhat ----------
echo "== Cau 3: Doanh thu cao nhat"
tail -n +2 movies.tsv | sort -t"$T" -k5,5nr | head -1 | cut -f5,6
echo "== Cau 3: Doanh thu thap nhat (bo phim revenue = 0 vi thieu du lieu)"
tail -n +2 movies.tsv | awk -F'\t' '$5+0 > 0' | sort -t"$T" -k5,5n | head -2 | cut -f5,6

# ---------- Cau 4: Tong doanh thu ----------
echo "== Cau 4: Tong doanh thu"
awk -F'\t' 'NR>1 {s += $5} END {printf "%.0f\n", s}' movies.tsv

# ---------- Cau 5: Top 10 loi nhuan (revenue - budget) ----------
echo "== Cau 5: Top 10 loi nhuan"
tail -n +2 movies.tsv | awk -F'\t' '{printf "%.0f\t%s\n", $5-$4, $6}' | sort -t"$T" -k1,1nr | head -10

# ---------- Cau 6: Dao dien / dien vien nhieu phim nhat ----------
echo "== Cau 6: Dao dien nhieu phim nhat"
tail -n +2 movies.tsv | cut -f9 | tr '|' '\n' | grep -v '^$' | sort | uniq -c | sort -k1,1nr | head -1
echo "== Cau 6: Dien vien dong nhieu phim nhat"
tail -n +2 movies.tsv | cut -f7 | tr '|' '\n' | grep -v '^$' | sort | uniq -c | sort -k1,1nr | head -1

# ---------- Cau 7: So phim theo the loai ----------
echo "== Cau 7: So phim theo the loai"
tail -n +2 movies.tsv | cut -f14 | tr '|' '\n' | grep -v '^$' | sort | uniq -c | sort -k1,1nr

# ---------- Cau 8: Y tuong phan tich them ----------
echo "== Cau 8a: Chat luong du lieu - so phim thieu doanh thu / kinh phi"
awk -F'\t' 'NR>1 {if($5==0)r++; if($4==0)b++} END {print "revenue=0:", r, " budget=0:", b}' movies.tsv
echo "== Cau 8b: Ty le doanh thu/kinh phi theo the loai (>=50 phim)"
awk -F'\t' 'NR>1 && $4>0 && $5>0 {n=split($14,g,"|"); for(i=1;i<=n;i++){c[g[i]]++; b[g[i]]+=$4; r[g[i]]+=$5}}
  END {for(k in c) if(c[k]>=50) printf "%.2f\t%d\t%s\n", r[k]/b[k], c[k], k}' movies.tsv | sort -t"$T" -k1,1nr
echo "== Cau 8c: Ty le phim lo (revenue < budget)"
awk -F'\t' 'NR>1 && $4>0 && $5>0 {n++; if($5<$4) l++} END {printf "%d/%d = %.1f%%\n", l, n, 100*l/n}' movies.tsv
echo "== Cau 8d: Dao dien diem TB cao nhat (>=5 phim, >=50 luot vote)"
awk -F'\t' 'NR>1 && $9!="" && $17>=50 {c[$9]++; s[$9]+=$18} END {for(k in c) if(c[k]>=5) printf "%.2f\t%d\t%s\n", s[k]/c[k], c[k], k}' movies.tsv | sort -t"$T" -k1,1nr | head -5
echo "== Cau 8e: So phim theo thap ky"
tail -n +2 movies.tsv | awk -F'\t' '{print int($19/10)*10}' | sort -n | uniq -c
