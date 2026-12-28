//! Escreve o texto do overlay na memória compartilhada do RivaTuner (RTSSSharedMemoryV2).
//! Quem desenha é o próprio RivaTuner, dentro do jogo, então aparece em tela cheia.

const OWNER: &[u8] = b"CLEAN";
const SIGNATURE: u32 = 0x5254_5353; // 'RTSS'

#[link(name = "kernel32")]
extern "system" {
    fn OpenFileMappingW(access: u32, inherit: i32, name: *const u16) -> isize;
    fn MapViewOfFile(mapping: isize, access: u32, high: u32, low: u32, bytes: usize) -> *mut u8;
    fn UnmapViewOfFile(address: *const u8) -> i32;
    fn CloseHandle(handle: isize) -> i32;
}

unsafe fn read(base: *const u8, offset: usize) -> u32 {
    std::ptr::read_unaligned(base.add(offset) as *const u32)
}

unsafe fn write_text(dst: *mut u8, max: usize, text: &[u8]) {
    let n = text.len().min(max - 1);
    std::ptr::copy_nonoverlapping(text.as_ptr(), dst, n);
    std::ptr::write_bytes(dst.add(n), 0, max - n);
}

/// Grava `text` na vaga do CLEAN (vazio libera a vaga). Devolve true se o RivaTuner
/// está dentro do programa `pid`, ou seja, se o texto vai mesmo aparecer no jogo.
pub fn show(text: &str, pid: u32) -> bool {
    let name: Vec<u16> = "RTSSSharedMemoryV2\0".encode_utf16().collect();
    unsafe {
        let mapping = OpenFileMappingW(0x6, 0, name.as_ptr());
        if mapping == 0 {
            return false;
        }
        let base = MapViewOfFile(mapping, 0x6, 0, 0, 0);
        if base.is_null() {
            CloseHandle(mapping);
            return false;
        }
        let hooked = write(base, text, pid);
        UnmapViewOfFile(base);
        CloseHandle(mapping);
        hooked
    }
}

unsafe fn write(base: *mut u8, text: &str, pid: u32) -> bool {
    if read(base, 0) != SIGNATURE || read(base, 4) < 0x0002_0007 {
        return false;
    }
    let (app_size, app_off, app_count) = (read(base, 8) as usize, read(base, 12) as usize, read(base, 16) as usize);
    let (size, off, count) = (read(base, 20) as usize, read(base, 24) as usize, read(base, 28) as usize);
    // cada vaga: texto curto[256], dono[256], texto longo[4096]
    if size < 512 + 4096 {
        return false;
    }
    let mut mine = None;
    let mut free = None;
    // a vaga 0 é do próprio RivaTuner
    for i in 1..count {
        let entry = base.add(off + i * size);
        let owner = std::slice::from_raw_parts(entry.add(256), OWNER.len() + 1);
        if &owner[..OWNER.len()] == OWNER && owner[OWNER.len()] == 0 {
            mine = Some(entry);
            break;
        }
        if owner[0] == 0 && free.is_none() {
            free = Some(entry);
        }
    }
    if text.is_empty() {
        if let Some(e) = mine {
            std::ptr::write_bytes(e, 0, size);
        }
    } else if let Some(e) = mine.or(free) {
        write_text(e.add(256), 256, OWNER);
        write_text(e.add(512), 4096, text.as_bytes());
    } else {
        return false;
    }
    let frame = read(base, 32).wrapping_add(1);
    std::ptr::write_unaligned(base.add(32) as *mut u32, frame);
    !text.is_empty() && pid != 0 && (0..app_count).any(|i| read(base, app_off + i * app_size) == pid)
}

#[link(name = "kernel32")]
extern "system" {
    fn GetTickCount() -> u32;
}

/// (FPS, tempo de quadro em ms) medidos pelo RivaTuner dentro do programa `pid`.
/// É o mesmo número que o MSI Afterburner mostra.
pub fn fps(pid: u32) -> Option<(f64, f64)> {
    if pid == 0 {
        return None;
    }
    let name: Vec<u16> = "RTSSSharedMemoryV2\0".encode_utf16().collect();
    unsafe {
        let mapping = OpenFileMappingW(0x4, 0, name.as_ptr());
        if mapping == 0 {
            return None;
        }
        let base = MapViewOfFile(mapping, 0x4, 0, 0, 0);
        let mut result = None;
        if !base.is_null() && read(base, 0) == SIGNATURE && read(base, 4) >= 0x0002_0000 {
            let (size, off, count) = (read(base, 8) as usize, read(base, 12) as usize, read(base, 16) as usize);
            for i in 0..count {
                // vaga: pid, nome[260], flags, time0, time1, quadros, tempo do quadro (µs)
                let e = off + i * size;
                if size < 284 || read(base, e) != pid {
                    continue;
                }
                let (t0, t1) = (read(base, e + 268), read(base, e + 272));
                let (frames, us) = (read(base, e + 276), read(base, e + 280));
                if t1 > t0 && frames > 0 && GetTickCount().wrapping_sub(t1) < 2000 {
                    let fps = frames as f64 * 1000.0 / (t1 - t0) as f64;
                    let ms = if us > 0 { us as f64 / 1000.0 } else { 1000.0 / fps };
                    result = Some((fps, ms));
                }
                break;
            }
        }
        if !base.is_null() {
            UnmapViewOfFile(base);
        }
        CloseHandle(mapping);
        result
    }
}

pub fn installed_path() -> Option<std::path::PathBuf> {
    ["ProgramFiles(x86)", "ProgramFiles"]
        .iter()
        .filter_map(|v| std::env::var_os(v))
        .map(|d| std::path::PathBuf::from(d).join("RivaTuner Statistics Server").join("RTSS.exe"))
        .find(|p| p.exists())
}

fn running() -> bool {
    let name: Vec<u16> = "RTSSSharedMemoryV2\0".encode_utf16().collect();
    unsafe {
        let mapping = OpenFileMappingW(0x4, 0, name.as_ptr());
        if mapping != 0 {
            CloseHandle(mapping);
        }
        mapping != 0
    }
}

/// Abre o RivaTuner instalado, se ainda não estiver aberto.
pub fn start() {
    if running() {
        return;
    }
    if let Some(exe) = installed_path() {
        let _ = std::process::Command::new(&exe).current_dir(exe.parent().unwrap_or(&exe)).spawn();
    }
}
