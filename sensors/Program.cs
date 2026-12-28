// Leitor de sensores do CLEAN. Usa a biblioteca LibreHardwareMonitorLib (MPL-2.0) e escreve
// uma linha de JSON por segundo na saída padrão. O app lê essa linha e mostra no overlay.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Threading;
using LibreHardwareMonitor.Hardware;

namespace ClearSensors
{
    internal static class Program
    {
        private static string F(float? v)
        {
            if (!v.HasValue || float.IsNaN(v.Value) || float.IsInfinity(v.Value)) return "null";
            return v.Value.ToString("0.##", CultureInfo.InvariantCulture);
        }

        // Procura o sensor pelo nome, na ordem de preferência; se nenhum casar, devolve o primeiro do tipo.
        // "Core #3", "CPU Core #3" ou "CPU Core #3 Thread #1" -> "3"
        private static string CoreNumber(string name)
        {
            int i = name.IndexOf("Core #", StringComparison.OrdinalIgnoreCase);
            if (i < 0 || name.IndexOf("Effective", StringComparison.OrdinalIgnoreCase) >= 0) return null;
            string rest = name.Substring(i + 6);
            int end = 0;
            while (end < rest.Length && char.IsDigit(rest[end])) end++;
            return end == 0 ? null : rest.Substring(0, end);
        }

        private static float? Pick(IHardware hw, SensorType type, string[] prefer)
        {
            foreach (string p in prefer)
            {
                foreach (ISensor s in hw.Sensors)
                {
                    if (s.SensorType != type || !s.Value.HasValue) continue;
                    if (s.Name.IndexOf(p, StringComparison.OrdinalIgnoreCase) >= 0) return s.Value;
                }
            }
            foreach (ISensor s in hw.Sensors)
            {
                if (s.SensorType == type && s.Value.HasValue) return s.Value;
            }
            return null;
        }

        // Média dos últimos 5 valores (1 s com leitura a cada 200 ms): uso de CPU e GPU oscila muito de um instante
        // para o outro, e a média de 1 s é a melhor estimativa do valor real.
        // Procura um sensor pelo nome exato (sem cair no "primeiro do tipo").
        private static float? Exact(IHardware hw, SensorType type, string name)
        {
            foreach (ISensor s in hw.Sensors)
            {
                if (s.SensorType == type && s.Value.HasValue && string.Equals(s.Name, name, StringComparison.OrdinalIgnoreCase)) return s.Value;
            }
            return null;
        }

        private static float? Avg(Queue<float> q, float? v)
        {
            if (v.HasValue && !float.IsNaN(v.Value) && !float.IsInfinity(v.Value))
            {
                q.Enqueue(v.Value);
                while (q.Count > 5) q.Dequeue();
            }
            if (q.Count == 0) return null;
            float s = 0f;
            foreach (float x in q) s += x;
            return s / q.Count;
        }

        private static int Main(string[] args)
        {
            // O leitor se encerra sozinho quando o CLEAN fecha, para não ficar preso na memória nem travar
            // a atualização de arquivos. Dois vigias: (1) o PID do CLEAN, recebido como argumento; (2) a
            // entrada padrão, que o CLEAN mantém aberta. Se a entrada já nascer fechada, ela é ignorada.
            int parentPid = 0;
            if (args != null && args.Length > 0) int.TryParse(args[0], out parentPid);

            if (parentPid > 0)
            {
                Thread pw = new Thread(() =>
                {
                    while (true)
                    {
                        try { System.Diagnostics.Process.GetProcessById(parentPid); }
                        catch (ArgumentException) { Environment.Exit(0); }
                        catch (Exception) { }
                        Thread.Sleep(1000);
                    }
                });
                pw.IsBackground = true;
                pw.Start();
            }

            Thread watcher = new Thread(() =>
            {
                DateTime t0 = DateTime.UtcNow;
                try { while (Console.In.Read() != -1) { } } catch (Exception) { }
                if ((DateTime.UtcNow - t0).TotalSeconds < 3) return; // entrada nasceu fechada: não é sinal de nada
                Environment.Exit(0);
            });
            watcher.IsBackground = true;
            watcher.Start();

            Computer pc = new Computer();
            pc.IsCpuEnabled = true;
            pc.IsGpuEnabled = true;
            try { pc.Open(); } catch (Exception) { }

            Queue<float> cpuQ = new Queue<float>();
            Queue<float> gpuQ = new Queue<float>();

            while (true)
            {
                float? cT = null, cL = null, cC = null, cP = null;
                float? gT = null, gL = null, gC = null, gP = null, gM = null, gF = null;
                float bestLoad = -1f;

                foreach (IHardware hw in pc.Hardware)
                {
                    try
                    {
                        hw.Update();
                        foreach (IHardware sh in hw.SubHardware) sh.Update();
                    }
                    catch (Exception) { }

                    if (hw.HardwareType == HardwareType.Cpu)
                    {
                        cT = Pick(hw, SensorType.Temperature, new[] { "CPU Package", "Core (Tctl/Tdie)", "Core (Tdie)", "Core (Tctl)", "Core Max", "Tctl", "Tdie" });
                        cL = Pick(hw, SensorType.Load, new[] { "CPU Total" });
                        cP = Pick(hw, SensorType.Power, new[] { "CPU Package", "Package" });
                        // clock só dos núcleos com carga >= 10% (como no Reset Explode): núcleo parado derruba a média
                        var load = new System.Collections.Generic.Dictionary<string, float>();
                        foreach (ISensor s in hw.Sensors)
                        {
                            string k = CoreNumber(s.Name);
                            if (k != null && s.SensorType == SensorType.Load && s.Value.HasValue)
                                load[k] = load.ContainsKey(k) ? Math.Max(load[k], s.Value.Value) : s.Value.Value;
                        }
                        float sum = 0f, busy = 0f; int n = 0, nb = 0;
                        foreach (ISensor s in hw.Sensors)
                        {
                            string k = CoreNumber(s.Name);
                            if (k != null && s.SensorType == SensorType.Clock && s.Value.HasValue)
                            {
                                sum += s.Value.Value; n++;
                                if (load.ContainsKey(k) && load[k] >= 10f) { busy += s.Value.Value; nb++; }
                            }
                        }
                        if (nb > 0) cC = busy / nb;
                        else if (n > 0) cC = sum / n;
                    }
                    else if (hw.HardwareType == HardwareType.GpuAmd || hw.HardwareType == HardwareType.GpuNvidia || hw.HardwareType == HardwareType.GpuIntel)
                    {
                        float? load = Pick(hw, SensorType.Load, new[] { "GPU Core" });
                        float l = load.HasValue ? load.Value : 0f;
                        // com mais de uma GPU, vale a que está trabalhando mais (a do jogo)
                        if (l > bestLoad)
                        {
                            bestLoad = l;
                            gL = load;
                            gT = Pick(hw, SensorType.Temperature, new[] { "GPU Core", "GPU Hot Spot" });
                            gC = Pick(hw, SensorType.Clock, new[] { "GPU Core" });
                            gP = Pick(hw, SensorType.Power, new[] { "GPU Package", "GPU Total", "GPU Core" });
                            gM = Pick(hw, SensorType.SmallData, new[] { "GPU Memory Used" });
                            // FPS que o próprio driver da AMD mede do app em tela cheia (-1 = ainda sem dado)
                            gF = Exact(hw, SensorType.Factor, "Fullscreen FPS");
                        }
                    }
                }

                cL = Avg(cpuQ, cL);
                gL = Avg(gpuQ, gL);

                try
                {
                    Console.WriteLine("{\"cpu_temp\":" + F(cT) + ",\"cpu_load\":" + F(cL) + ",\"cpu_clock\":" + F(cC) + ",\"cpu_power\":" + F(cP)
                        + ",\"gpu_temp\":" + F(gT) + ",\"gpu_load\":" + F(gL) + ",\"gpu_clock\":" + F(gC) + ",\"gpu_power\":" + F(gP) + ",\"gpu_mem_mb\":" + F(gM) + ",\"fps\":" + F(gF) + "}");
                    Console.Out.Flush();
                }
                catch (Exception)
                {
                    return 0; // o app fechou a conversa: encerra
                }
                Thread.Sleep(200);
            }
        }
    }
}
