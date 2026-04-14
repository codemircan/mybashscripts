#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════╗
# ║           AUTOMATE.SH — Linux Otomasyon Merkezi              ║
# ║           by: hacker-toolkit | bash 5.x+                     ║
# ╚══════════════════════════════════════════════════════════════╝
# Kullanım: chmod +x automate.sh && ./automate.sh

set -euo pipefail
IFS=$'\n\t'

# ─── RENKLER ────────────────────────────────────────────────────
R='\033[0;31m'   # Kırmızı
G='\033[0;32m'   # Yeşil
Y='\033[1;33m'   # Sarı
C='\033[0;36m'   # Cyan
B='\033[0;34m'   # Mavi
M='\033[0;35m'   # Mor
W='\033[1;37m'   # Beyaz (bold)
DIM='\033[2m'    # Soluk
NC='\033[0m'     # Sıfırla
BOLD='\033[1m'

# ─── AYARLAR ────────────────────────────────────────────────────
LOG_FILE="$HOME/.automate.log"
BACKUP_DIR="$HOME/backups"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
SCRIPT_VERSION="2.1.0"

# ─── YARDIMCI FONKSİYONLAR ──────────────────────────────────────

log() {
    echo "[$TIMESTAMP] $*" >> "$LOG_FILE"
}

info()    { echo -e "${C}[INFO]${NC}  $*"; log "INFO: $*"; }
success() { echo -e "${G}[OK]${NC}    $*"; log "OK: $*"; }
warn()    { echo -e "${Y}[WARN]${NC}  $*"; log "WARN: $*"; }
error()   { echo -e "${R}[ERR]${NC}   $*"; log "ERROR: $*"; }
die()     { error "$*"; exit 1; }

confirm() {
    local msg="${1:-Devam edilsin mi?}"
    echo -e "${Y}${msg} [e/H]${NC} \c"
    read -r ans
    [[ "${ans,,}" == "e" ]]
}

press_enter() {
    echo -e "\n${DIM}[ENTER'a bas...]${NC}"
    read -r
}

require_root() {
    [[ $EUID -eq 0 ]] || die "Bu işlem için root yetkisi gerekli. sudo ile çalıştır."
}

spinner() {
    local pid=$1 msg="${2:-İşleniyor}"
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    while kill -0 "$pid" 2>/dev/null; do
        printf "\r${C}${frames[$((i % 10))]}${NC} ${msg}..."
        ((i++)); sleep 0.1
    done
    printf "\r${G}✔${NC} ${msg} tamamlandı.   \n"
}

# ─── HEADER ─────────────────────────────────────────────────────

print_header() {
    clear
    echo -e "${C}"
    cat << 'EOF'
  █████╗ ██╗   ██╗████████╗ ██████╗ ███╗   ███╗ █████╗ ████████╗███████╗
 ██╔══██╗██║   ██║╚══██╔══╝██╔═══██╗████╗ ████║██╔══██╗╚══██╔══╝██╔════╝
 ███████║██║   ██║   ██║   ██║   ██║██╔████╔██║███████║   ██║   █████╗  
 ██╔══██║██║   ██║   ██║   ██║   ██║██║╚██╔╝██║██╔══██║   ██║   ██╔══╝  
 ██║  ██║╚██████╔╝   ██║   ╚██████╔╝██║ ╚═╝ ██║██║  ██║   ██║   ███████╗
 ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ ╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚══════╝
EOF
    echo -e "${NC}"
    echo -e "  ${DIM}v${SCRIPT_VERSION} │ $(date '+%d %b %Y, %H:%M') │ $(whoami)@$(hostname)${NC}"
    echo -e "  ${DIM}─────────────────────────────────────────────────────${NC}\n"
}

# ─── ANA MENÜ ───────────────────────────────────────────────────

main_menu() {
    print_header
    echo -e "  ${W}MODÜLLER${NC}\n"
    echo -e "  ${C}[1]${NC} 🔄  Sistem Güncelleme & Temizlik"
    echo -e "  ${C}[2]${NC} 💾  Yedekleme Yöneticisi"
    echo -e "  ${C}[3]${NC} ⏰  Cron Job Yöneticisi"
    echo -e "  ${C}[4]${NC} ⚡  Süreç & Port Yöneticisi"
    echo -e "  ${C}[5]${NC} 🗂️  Dosya Organizatörü"
    echo -e "  ${C}[6]${NC} 🐙  Git Otomasyon"
    echo -e "  ${C}[7]${NC} 🐳  Docker Temizlik"
    echo -e "  ${C}[8]${NC} 📊  Sistem Raporu"
    echo -e "  ${C}[9]${NC} 📋  Log Görüntüle"
    echo -e "  ${R}[0]${NC} ✖   Çıkış\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r choice
    route_menu "$choice"
}

route_menu() {
    case "$1" in
        1) module_system_update ;;
        2) module_backup ;;
        3) module_cron ;;
        4) module_process ;;
        5) module_files ;;
        6) module_git ;;
        7) module_docker ;;
        8) module_sysreport ;;
        9) module_logs ;;
        0) echo -e "\n${G}Güle güle.${NC}\n"; exit 0 ;;
        *) warn "Geçersiz seçim."; sleep 1; main_menu ;;
    esac
}

# ─── MODÜL 1: SİSTEM GÜNCELLEME ─────────────────────────────────

module_system_update() {
    print_header
    echo -e "${W}🔄 SİSTEM GÜNCELLEME & TEMİZLİK${NC}\n"

    # Distro tespiti
    if command -v apt &>/dev/null; then
        PKG_MANAGER="apt"
    elif command -v dnf &>/dev/null; then
        PKG_MANAGER="dnf"
    elif command -v pacman &>/dev/null; then
        PKG_MANAGER="pacman"
    else
        die "Desteklenen paket yöneticisi bulunamadı."
    fi

    info "Paket yöneticisi: ${BOLD}$PKG_MANAGER${NC}"
    confirm "Sistem güncellensin mi?" || { main_menu; return; }

    case "$PKG_MANAGER" in
        apt)
            sudo apt update -qq &
            spinner $! "Paket listesi güncelleniyor"
            sudo apt upgrade -y &
            spinner $! "Paketler yükseltiliyor"
            sudo apt autoremove -y &>/dev/null &
            spinner $! "Gereksiz paketler temizleniyor"
            sudo apt autoclean -q &>/dev/null
            ;;
        dnf)
            sudo dnf upgrade -y &
            spinner $! "DNF güncelleniyor"
            sudo dnf autoremove -y &>/dev/null &
            spinner $! "Temizlik yapılıyor"
            ;;
        pacman)
            sudo pacman -Syu --noconfirm &
            spinner $! "Pacman güncelleniyor"
            ;;
    esac

    # Cache temizlik
    if confirm "Journal logları temizlensin mi? (>2 hafta eski)"; then
        sudo journalctl --vacuum-time=2weeks &>/dev/null
        success "Journal logları temizlendi."
    fi

    # /tmp temizlik
    if confirm "/tmp klasörü temizlensin mi?"; then
        find /tmp -type f -atime +7 -delete 2>/dev/null || true
        success "/tmp temizlendi."
    fi

    success "Sistem güncelleme tamamlandı!"
    log "Sistem güncelleme yapıldı. PKG=$PKG_MANAGER"
    press_enter; main_menu
}

# ─── MODÜL 2: YEDEKLEME ─────────────────────────────────────────

module_backup() {
    print_header
    echo -e "${W}💾 YEDEKLEME YÖNETİCİSİ${NC}\n"
    echo -e "  ${C}[1]${NC} Dizin yedekle (tar.gz)"
    echo -e "  ${C}[2]${NC} Yedekleri listele"
    echo -e "  ${C}[3]${NC} Eski yedekleri sil (30+ gün)"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r bchoice

    mkdir -p "$BACKUP_DIR"

    case "$bchoice" in
        1)
            echo -e "\n${Y}Yedeklenecek dizin (tam yol):${NC} \c"
            read -r src_dir
            [[ -d "$src_dir" ]] || { error "Dizin bulunamadı: $src_dir"; press_enter; module_backup; return; }

            local bname
            bname="$(basename "$src_dir")_$(date '+%Y%m%d_%H%M%S').tar.gz"
            local dest="$BACKUP_DIR/$bname"

            tar -czf "$dest" -C "$(dirname "$src_dir")" "$(basename "$src_dir")" &
            spinner $! "Yedekleniyor: $src_dir"

            local size
            size=$(du -sh "$dest" | cut -f1)
            success "Yedek oluşturuldu: ${BOLD}$dest${NC} (${size})"
            log "Yedek oluşturuldu: $dest"
            ;;
        2)
            echo -e "\n${W}Mevcut Yedekler:${NC}\n"
            if ls "$BACKUP_DIR"/*.tar.gz &>/dev/null; then
                ls -lh "$BACKUP_DIR"/*.tar.gz | awk '{print "  " $NF "\t" $5 "\t" $6, $7, $8}'
            else
                warn "Henüz yedek yok."
            fi
            ;;
        3)
            local count
            count=$(find "$BACKUP_DIR" -name "*.tar.gz" -mtime +30 | wc -l)
            info "30 günden eski ${count} yedek bulundu."
            if [[ $count -gt 0 ]] && confirm "Silinsin mi?"; then
                find "$BACKUP_DIR" -name "*.tar.gz" -mtime +30 -delete
                success "${count} eski yedek silindi."
                log "Eski yedekler silindi: $count adet"
            fi
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_backup
}

# ─── MODÜL 3: CRON YÖNETİCİSİ ───────────────────────────────────

module_cron() {
    print_header
    echo -e "${W}⏰ CRON JOB YÖNETİCİSİ${NC}\n"
    echo -e "  ${C}[1]${NC} Mevcut cron jobları listele"
    echo -e "  ${C}[2]${NC} Yeni cron job ekle"
    echo -e "  ${C}[3]${NC} Cron job sil"
    echo -e "  ${C}[4]${NC} Cron sözdizimi yardımcısı"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r cchoice

    case "$cchoice" in
        1)
            echo -e "\n${W}Mevcut Cron Joblar:${NC}\n"
            if crontab -l 2>/dev/null | grep -v '^#' | grep -v '^$'; then
                :
            else
                warn "Hiç cron job tanımlı değil."
            fi
            ;;
        2)
            echo -e "\n${Y}Cron ifadesi (örn: 0 2 * * *):${NC} \c"
            read -r cron_time
            echo -e "${Y}Çalıştırılacak komut:${NC} \c"
            read -r cron_cmd
            (crontab -l 2>/dev/null; echo "$cron_time $cron_cmd") | crontab -
            success "Cron job eklendi: ${DIM}$cron_time $cron_cmd${NC}"
            log "Cron eklendi: $cron_time $cron_cmd"
            ;;
        3)
            echo -e "\n${W}Mevcut Joblar:${NC}\n"
            mapfile -t jobs < <(crontab -l 2>/dev/null | grep -v '^#' | grep -v '^$')
            if [[ ${#jobs[@]} -eq 0 ]]; then
                warn "Silinecek cron job yok."; press_enter; module_cron; return
            fi
            local i=1
            for job in "${jobs[@]}"; do
                echo -e "  ${C}[$i]${NC} $job"
                ((i++))
            done
            echo -e "\n${Y}Silinecek numara:${NC} \c"
            read -r del_idx
            unset "jobs[$((del_idx-1))]"
            printf '%s\n' "${jobs[@]}" | crontab -
            success "Cron job silindi."
            log "Cron job silindi: satır $del_idx"
            ;;
        4)
            echo -e "\n${W}Cron Sözdizimi Rehberi:${NC}\n"
            echo -e "  ${DIM}┌──────── dakika (0-59)"
            echo -e "  │ ┌────── saat (0-23)"
            echo -e "  │ │ ┌──── gün/ay (1-31)"
            echo -e "  │ │ │ ┌── ay (1-12)"
            echo -e "  │ │ │ │ ┌ gün/hafta (0=Pazar)"
            echo -e "  │ │ │ │ │${NC}"
            echo -e "  ${G}* * * * *  komut${NC}\n"
            echo -e "  ${C}Örnekler:${NC}"
            echo -e "  ${G}0 2 * * *${NC}     → Her gece 02:00'de"
            echo -e "  ${G}*/15 * * * *${NC}  → Her 15 dakikada bir"
            echo -e "  ${G}0 9 * * 1${NC}     → Her Pazartesi 09:00'da"
            echo -e "  ${G}@reboot${NC}       → Sistem açılışında"
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_cron
}

# ─── MODÜL 4: SÜREÇ & PORT YÖNETİCİSİ ──────────────────────────

module_process() {
    print_header
    echo -e "${W}⚡ SÜREÇ & PORT YÖNETİCİSİ${NC}\n"
    echo -e "  ${C}[1]${NC} Port kullanan süreci bul & öldür"
    echo -e "  ${C}[2]${NC} İsme göre süreç öldür"
    echo -e "  ${C}[3]${NC} En çok CPU kullanan 10 süreç"
    echo -e "  ${C}[4]${NC} En çok RAM kullanan 10 süreç"
    echo -e "  ${C}[5]${NC} Açık portları listele"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r pchoice

    case "$pchoice" in
        1)
            echo -e "\n${Y}Port numarası:${NC} \c"
            read -r port
            local pinfo
            pinfo=$(ss -tlnp "sport = :$port" 2>/dev/null || netstat -tlnp 2>/dev/null | grep ":$port ")
            if [[ -z "$pinfo" ]]; then
                warn "Port $port'ta dinleyen süreç yok."
            else
                echo -e "\n${W}Bulunan süreç:${NC}\n$pinfo\n"
                local pid
                pid=$(echo "$pinfo" | grep -oP 'pid=\K[0-9]+' || echo "$pinfo" | awk '{print $7}' | grep -oP '[0-9]+' | head -1)
                [[ -n "$pid" ]] && confirm "PID ${pid} öldürülsün mü?" && kill -9 "$pid" && success "PID $pid öldürüldü."
            fi
            ;;
        2)
            echo -e "\n${Y}Süreç adı (kısmi):${NC} \c"
            read -r pname
            local pids
            pids=$(pgrep -f "$pname" 2>/dev/null || true)
            if [[ -z "$pids" ]]; then
                warn "'$pname' adıyla eşleşen süreç yok."
            else
                ps -p "$pids" -o pid,ppid,cmd,%cpu,%mem
                confirm "Tüm '$pname' süreçleri öldürülsün mü?" && pkill -f "$pname" && success "Süreçler öldürüldü."
            fi
            ;;
        3)
            echo -e "\n${W}En Çok CPU Kullanan:${NC}\n"
            ps aux --sort=-%cpu | head -11 | awk 'NR==1{print "  " $0} NR>1{printf "  %-8s %-6s %-5s %s\n", $2, $3"%", $4"%", $11}'
            ;;
        4)
            echo -e "\n${W}En Çok RAM Kullanan:${NC}\n"
            ps aux --sort=-%mem | head -11 | awk 'NR==1{print "  " $0} NR>1{printf "  %-8s %-6s %-5s %s\n", $2, $4"%", $3"%", $11}'
            ;;
        5)
            echo -e "\n${W}Açık & Dinleyen Portlar:${NC}\n"
            ss -tlnp | awk 'NR>1{print "  " $0}' 2>/dev/null || \
            netstat -tlnp 2>/dev/null | awk 'NR>2{print "  " $0}'
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_process
}

# ─── MODÜL 5: DOSYA ORGANİZATÖRÜ ────────────────────────────────

module_files() {
    print_header
    echo -e "${W}🗂️  DOSYA ORGANİZATÖRÜ${NC}\n"
    echo -e "  ${C}[1]${NC} Downloads klasörünü uzantıya göre sırala"
    echo -e "  ${C}[2]${NC} Büyük dosyaları bul (100MB+)"
    echo -e "  ${C}[3]${NC} Yinelenen dosyaları bul (md5)"
    echo -e "  ${C}[4]${NC} Eski dosyaları bul & sil (90+ gün)"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r fchoice

    case "$fchoice" in
        1)
            local target="${HOME}/Downloads"
            [[ -d "$target" ]] || { warn "Downloads klasörü bulunamadı."; press_enter; module_files; return; }
            info "Düzenleniyor: $target"
            local moved=0
            while IFS= read -r -d '' file; do
                local ext="${file##*.}"
                ext="${ext,,}"
                local dest_dir="$target/sorted/$ext"
                mkdir -p "$dest_dir"
                mv "$file" "$dest_dir/" 2>/dev/null && ((moved++)) || true
            done < <(find "$target" -maxdepth 1 -type f -print0)
            success "${moved} dosya uzantıya göre taşındı → $target/sorted/"
            log "Downloads organize edildi: $moved dosya"
            ;;
        2)
            echo -e "\n${Y}Aranacak dizin (boş=Ana dizin):${NC} \c"
            read -r search_dir
            search_dir="${search_dir:-$HOME}"
            echo -e "\n${W}100MB+ Dosyalar:${NC}\n"
            find "$search_dir" -type f -size +100M -printf "  %s\t%p\n" 2>/dev/null \
                | sort -rn \
                | awk '{printf "  %6.1f MB  %s\n", $1/1048576, $2}' \
                | head -20
            ;;
        3)
            echo -e "\n${Y}Taranan dizin:${NC} \c"
            read -r dup_dir
            dup_dir="${dup_dir:-$HOME}"
            info "MD5 hesaplanıyor, bu biraz sürebilir..."
            echo -e "\n${W}Yinelenen Dosyalar (MD5):${NC}\n"
            find "$dup_dir" -type f -exec md5sum {} \; 2>/dev/null \
                | sort \
                | uniq -w32 -D \
                | awk '{print "  " $2 "\t[" $1 "]"}' \
                | head -40
            ;;
        4)
            echo -e "\n${Y}Hedef dizin:${NC} \c"
            read -r old_dir
            [[ -d "$old_dir" ]] || { error "Dizin bulunamadı."; press_enter; module_files; return; }
            local count
            count=$(find "$old_dir" -type f -atime +90 | wc -l)
            warn "${count} dosya 90+ gündür erişilmemiş."
            confirm "Hepsi silinsin mi?" && \
                find "$old_dir" -type f -atime +90 -delete && \
                success "${count} eski dosya silindi."
            log "Eski dosyalar silindi: $old_dir ($count adet)"
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_files
}

# ─── MODÜL 6: GIT OTOMASYON ─────────────────────────────────────

module_git() {
    print_header
    echo -e "${W}🐙 GIT OTOMASYON${NC}\n"
    echo -e "  ${C}[1]${NC} Hızlı commit & push (add all → commit → push)"
    echo -e "  ${C}[2]${NC} Tüm alt-dizinlerdeki repolar güncelle (git pull)"
    echo -e "  ${C}[3]${NC} Repo durumunu kontrol et"
    echo -e "  ${C}[4]${NC} Eski branch'leri temizle"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r gchoice

    case "$gchoice" in
        1)
            command -v git &>/dev/null || die "git yüklü değil."
            git rev-parse --git-dir &>/dev/null || die "Bu dizin bir git reposu değil."
            echo -e "\n${Y}Commit mesajı:${NC} \c"
            read -r msg
            [[ -z "$msg" ]] && msg="chore: auto-commit $(date '+%Y-%m-%d %H:%M')"
            git add -A
            git commit -m "$msg" || warn "Commit edilecek değişiklik yok."
            git push && success "Push tamamlandı!" || error "Push başarısız."
            log "Git commit+push: $msg"
            ;;
        2)
            echo -e "\n${Y}Repo kök dizini (boş=şu an):${NC} \c"
            read -r repos_dir
            repos_dir="${repos_dir:-.}"
            echo ""
            while IFS= read -r -d '' repo; do
                local rname
                rname=$(basename "$(dirname "$repo")")
                echo -e "  ${C}→${NC} $rname"
                git -C "$(dirname "$repo")" pull --ff-only 2>&1 | sed 's/^/    /'
            done < <(find "$repos_dir" -maxdepth 3 -name ".git" -type d -print0)
            success "Tüm repolar güncellendi."
            ;;
        3)
            git rev-parse --git-dir &>/dev/null || die "Git reposu değil."
            echo -e "\n${W}Repo Durumu:${NC}\n"
            echo -e "  ${C}Branch:${NC} $(git branch --show-current)"
            echo -e "  ${C}Remote:${NC} $(git remote -v | head -1)"
            echo -e "  ${C}Son commit:${NC} $(git log -1 --format='%h %s (%cr)')\n"
            git status -s | sed 's/^/  /'
            ;;
        4)
            git rev-parse --git-dir &>/dev/null || die "Git reposu değil."
            echo -e "\n${W}Merge edilmiş branch'ler:${NC}\n"
            git branch --merged | grep -vE '^\*|main|master|develop' | sed 's/^/  /'
            confirm "Bu branch'ler silinsin mi?" && \
                git branch --merged | grep -vE '^\*|main|master|develop' | xargs -r git branch -d && \
                success "Branch'ler temizlendi."
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_git
}

# ─── MODÜL 7: DOCKER TEMİZLİK ───────────────────────────────────

module_docker() {
    print_header
    echo -e "${W}🐳 DOCKER TEMİZLİK${NC}\n"
    command -v docker &>/dev/null || { warn "Docker yüklü değil."; press_enter; main_menu; return; }

    echo -e "  ${C}[1]${NC} Durmuş containerları sil"
    echo -e "  ${C}[2]${NC} Kullanılmayan image'ları sil (dangling)"
    echo -e "  ${C}[3]${NC} Tüm temizliği yap (prune)"
    echo -e "  ${C}[4]${NC} Docker disk kullanımı"
    echo -e "  ${C}[0]${NC} Geri dön\n"
    echo -e "  ${Y}Seçim:${NC} \c"
    read -r dchoice

    case "$dchoice" in
        1)
            local stopped
            stopped=$(docker ps -aq -f status=exited | wc -l)
            info "${stopped} durmuş container bulundu."
            confirm "Silinsin mi?" && docker rm "$(docker ps -aq -f status=exited)" && success "Containerlar silindi."
            ;;
        2)
            local dangling
            dangling=$(docker images -q -f dangling=true | wc -l)
            info "${dangling} dangling image bulundu."
            confirm "Silinsin mi?" && docker rmi "$(docker images -q -f dangling=true)" 2>/dev/null && success "Image'lar silindi."
            ;;
        3)
            warn "Bu işlem: container, image, volume ve network'leri temizler!"
            confirm "Devam edilsin mi?" && docker system prune -af --volumes && success "Docker temizlendi."
            log "Docker system prune çalıştırıldı."
            ;;
        4)
            echo -e "\n${W}Docker Disk Kullanımı:${NC}\n"
            docker system df | sed 's/^/  /'
            ;;
        0) main_menu; return ;;
    esac
    press_enter; module_docker
}

# ─── MODÜL 8: SİSTEM RAPORU ─────────────────────────────────────

module_sysreport() {
    print_header
    echo -e "${W}📊 SİSTEM RAPORU${NC}\n"

    # CPU
    local cpu_model cpu_usage
    cpu_model=$(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)
    cpu_usage=$(top -bn1 | grep 'Cpu(s)' | awk '{print $2}' | cut -d. -f1)
    echo -e "  ${C}CPU Model   :${NC} $cpu_model"
    echo -e "  ${C}CPU Kullanım:${NC} ${cpu_usage}%"

    # RAM
    local mem_total mem_used mem_free
    mem_total=$(free -h | awk '/^Mem:/{print $2}')
    mem_used=$(free -h | awk '/^Mem:/{print $3}')
    mem_free=$(free -h | awk '/^Mem:/{print $4}')
    echo -e "  ${C}RAM Toplam  :${NC} $mem_total  ${C}Kullanılan:${NC} $mem_used  ${C}Boş:${NC} $mem_free"

    # Disk
    echo -e "\n  ${W}Disk Durumu:${NC}"
    df -h | grep -vE 'tmpfs|udev|loop' | awk 'NR>1{printf "  %-20s %6s / %-6s (%s kullanımda)\n", $6, $3, $2, $5}'

    # Uptime
    echo -e "\n  ${C}Çalışma Süresi:${NC} $(uptime -p)"
    echo -e "  ${C}Hostname       :${NC} $(hostname -f 2>/dev/null || hostname)"
    echo -e "  ${C}Kernel         :${NC} $(uname -r)"
    echo -e "  ${C}Distro         :${NC} $(. /etc/os-release && echo "$PRETTY_NAME")"

    # Ağ arayüzleri
    echo -e "\n  ${W}Ağ Arayüzleri:${NC}"
    ip -br addr show 2>/dev/null | grep -v '^lo' | awk '{printf "  %-12s %-10s %s\n", $1, $2, $3}'

    # Son 5 login
    echo -e "\n  ${W}Son Girişler:${NC}"
    last -n 5 | head -5 | awk '{print "  " $0}'

    log "Sistem raporu görüntülendi."
    press_enter; main_menu
}

# ─── MODÜL 9: LOG ───────────────────────────────────────────────

module_logs() {
    print_header
    echo -e "${W}📋 AUTOMATE.SH LOG${NC}\n"
    echo -e "  ${DIM}Dosya: $LOG_FILE${NC}\n"

    if [[ -f "$LOG_FILE" ]]; then
        tail -30 "$LOG_FILE" | while IFS= read -r line; do
            if [[ "$line" == *"ERROR"* ]]; then
                echo -e "  ${R}$line${NC}"
            elif [[ "$line" == *"WARN"* ]]; then
                echo -e "  ${Y}$line${NC}"
            elif [[ "$line" == *"OK"* ]]; then
                echo -e "  ${G}$line${NC}"
            else
                echo -e "  ${DIM}$line${NC}"
            fi
        done
        echo ""
        confirm "Log dosyası temizlensin mi?" && > "$LOG_FILE" && success "Log temizlendi."
    else
        warn "Henüz log dosyası oluşmamış."
    fi
    press_enter; main_menu
}

# ─── BAŞLANGIÇ ───────────────────────────────────────────────────

# Ctrl+C yakalama
trap 'echo -e "\n\n${R}İptal edildi.${NC}\n"; exit 1' INT TERM

# İlk çalıştırmada log dosyası oluştur
touch "$LOG_FILE"
log "=== automate.sh başlatıldı (v$SCRIPT_VERSION) ==="

# Ana döngü
while true; do
    main_menu
done
