//! FPS pelo ETW, sem injetar nada no jogo. Portado de FrameMonitor.cs do Reset Explode
//! (MIT, (c) 2026 Gustavo; licença completa em THIRD-PARTY-NOTICES.md).
use ferrisetw::{parser::{Parser, Pointer}, provider::Provider, schema_locator::SchemaLocator, trace::UserTrace, EventRecord};
use std::collections::{HashMap, VecDeque};
use std::sync::Mutex;
use std::time::Instant;

const SESSION: &str = "CLEAN-Frames";
const DXGI: u128 = 0xCA11C036_0102_4A2D_A6AD_F03CFED5D3C9;
const D3D9: u128 = 0x783ACA0A_790E_4D7F_8451_AA850511C6B9;
const HISTORY_MS: f64 = 10_000.0;

/// (pid, swap chain) -> (instantes dos Present em ms, quando chegou o último evento)
static PRESENTS: Mutex<Option<HashMap<(u32, usize), (VecDeque<f64>, Instant)>>> = Mutex::new(None);
static TRACE: Mutex<Option<UserTrace>> = Mutex::new(None);

pub struct Stats {
    pub fps: f64,
    pub frametime: f64,
    pub low1: f64,
    pub recent: Vec<f64>,
}

fn record(key: (u32, usize), ms: f64) {
    if let Ok(mut g) = PRESENTS.lock() {
        let map = g.get_or_insert_with(HashMap::new);
        let entry = map.entry(key).or_insert_with(|| (VecDeque::new(), Instant::now()));
        entry.0.push_back(ms);
        while entry.0.front().map(|t| *t < ms - HISTORY_MS).unwrap_or(false) {
            entry.0.pop_front();
        }
        entry.1 = Instant::now();
    }
}

fn provider(guid: u128, present_id: u16, chain_field: &'static str) -> Provider {
    Provider::by_guid(guid)
        .add_callback(move |r: &EventRecord, locator: &SchemaLocator| {
            if r.event_id() == present_id {
                let mut chain = 0usize;
                if let Ok(schema) = locator.event_schema(r) {
                    let parser = Parser::create(r, &schema);
                    // DXGI_PRESENT_TEST não mostra quadro nenhum
                    if parser.try_parse::<u32>("Flags").map(|f| f & 1 != 0).unwrap_or(false) {
                        return;
                    }
                    if let Ok(p) = parser.try_parse::<Pointer>(chain_field) {
                        chain = *p;
                    }
                }
                // relógio do evento em unidades de 100 ns
                record((r.process_id(), chain), r.raw_timestamp() as f64 / 10_000.0);
            }
        })
        .build()
}

/// Liga a escuta (precisa de administrador). Se falhar, o overlay continua usando o PresentMon.
pub fn start() {
    let Ok(mut trace) = TRACE.lock() else { return };
    if trace.is_some() {
        return;
    }
    // derruba uma sessão antiga com o mesmo nome (app fechado à força)
    let _ = ferrisetw::trace::stop_trace_by_name(SESSION);
    *trace = UserTrace::new()
        .named(SESSION.to_string())
        .enable(provider(DXGI, 42, "pIDXGISwapChain"))
        .enable(provider(D3D9, 1, "pSwapchain"))
        .start_and_process()
        .ok();
}

pub fn stop() {
    if let Ok(mut trace) = TRACE.lock() {
        if let Some(t) = trace.take() {
            let _ = t.stop();
        }
    }
}

/// Mesmas contas do Reset Explode: FPS do último segundo e 1% low pelo percentil 99 dos últimos 10 s.
pub fn stats(pid: u32) -> Option<Stats> {
    let ts: Vec<f64> = {
        let g = PRESENTS.lock().ok()?;
        // a superfície do jogo é a que mais entregou quadros no último segundo
        let (q, _) = g
            .as_ref()?
            .iter()
            .filter(|(k, v)| k.0 == pid && v.0.len() >= 3 && v.1.elapsed().as_secs_f64() <= 2.0)
            .map(|(_, v)| v)
            .max_by_key(|v| {
                let last = v.0.back().copied().unwrap_or(0.0);
                v.0.iter().rev().take_while(|t| **t >= last - 1000.0).count()
            })?;
        q.iter().copied().collect()
    };
    let last = *ts.last()?;
    let first = ts.iter().position(|t| *t >= last - 1000.0)?;
    let span = last - ts[first];
    let frames = ts.len() - 1 - first;
    if span <= 0.0 || frames == 0 {
        return None;
    }
    let fps = frames as f64 * 1000.0 / span;
    let times: Vec<f64> = ts.windows(2).map(|w| w[1] - w[0]).collect();
    let mut sorted = times.clone();
    sorted.sort_by(|a, b| a.partial_cmp(b).unwrap_or(std::cmp::Ordering::Equal));
    let p99 = sorted[((sorted.len() as f64 * 0.99) as usize).min(sorted.len() - 1)];
    let low1 = if p99 > 0.0 { 1000.0 / p99 } else { 0.0 };
    let recent = times[times.len().saturating_sub(120)..].to_vec();
    Some(Stats { fps, frametime: 1000.0 / fps, low1, recent })
}

#[link(name = "kernel32")]
extern "system" {
    fn OpenProcess(access: u32, inherit: i32, pid: u32) -> isize;
    fn QueryFullProcessImageNameW(process: isize, flags: u32, name: *mut u16, size: *mut u32) -> i32;
    fn CloseHandle(handle: isize) -> i32;
}

/// Nome do .exe de um processo.
pub fn process_name(pid: u32) -> Option<String> {
    process_path(pid).and_then(|p| p.rsplit('\\').next().map(|s| s.to_string()))
}

/// Caminho completo do .exe de um processo.
pub fn process_path(pid: u32) -> Option<String> {
    unsafe {
        let h = OpenProcess(0x1000, 0, pid);
        if h == 0 {
            return None;
        }
        let mut buf = [0u16; 520];
        let mut len = buf.len() as u32;
        let ok = QueryFullProcessImageNameW(h, 0, buf.as_mut_ptr(), &mut len);
        CloseHandle(h);
        if ok == 0 {
            return None;
        }
        Some(String::from_utf16_lossy(&buf[..len as usize]))
    }
}
