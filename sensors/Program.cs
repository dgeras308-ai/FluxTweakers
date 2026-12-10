// Leitor de sensores do CLEAN. Usa a biblioteca LibreHardwareMonitorLib (MPL-2.0) e escreve
// uma linha de JSON por segundo na saída padrão. O app lê essa linha e mostra no overlay.
using System;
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

        private static int Main()
        {
            // O CLEAN mantém a entrada padrão aberta. Quando o app fecha (ou é encerrado, ou o instalador
            // o derruba), ela fecha junto: este leitor percebe na hora e sai, sem ficar preso na memória
            // nem travar a atualização do arquivo.
            Thread watcher = new Thread(() =>
            {
                try { while (Console.In.Read() != -1) { } } catch (Exception) { }
                Environment.Exit(0);
            });
            watcher.IsBackground = true;
            watcher.Start();

            Computer pc = new Computer();
            pc.IsCpuEnabled = true;
            pc.IsGpuEnabled = true;
            try { pc.Open(); } catch (Exception) { }

            while (true)
            {
                float? cT = null, cL = null, cC = null, cP = null;
                float? gT = null, gL = null, gC = null, gP = null, gM = null;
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
                        float sum = 0f; int n = 0;
                        foreach (ISensor s in hw.Sensors)
                        {
                            if (s.SensorType == SensorType.Clock && s.Value.HasValue && s.Name.StartsWith("Core #", StringComparison.OrdinalIgnoreCase))
                            {
                                sum += s.Value.Value; n++;
                            }
                        }
                        if (n > 0) cC = sum / n;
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
                        }
                    }
                }

                try
                {
                    Console.WriteLine("{\"cpu_temp\":" + F(cT) + ",\"cpu_load\":" + F(cL) + ",\"cpu_clock\":" + F(cC) + ",\"cpu_power\":" + F(cP)
                        + ",\"gpu_temp\":" + F(gT) + ",\"gpu_load\":" + F(gL) + ",\"gpu_clock\":" + F(gC) + ",\"gpu_power\":" + F(gP) + ",\"gpu_mem_mb\":" + F(gM) + "}");
                    Console.Out.Flush();
                }
                catch (Exception)
                {
                    return 0; // o app fechou a conversa: encerra
                }
                Thread.Sleep(1000);
            }
        }
    }
}
