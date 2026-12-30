namespace Paraverse.Sim.World;

public sealed class SimulationClock
{
    public const double FixedDeltaSec = 0.05; // 20 Hz deterministic sim step
    private const int MaxTicksPerFrame = 8;

    private double _accumulator;

    public bool IsPaused { get; set; }
    public double TimeScale { get; private set; } = 1.0;
    public double ElapsedSimSeconds { get; private set; }
    public long TickCount { get; private set; }

    public static readonly double[] AllowedTimeScales = { 0.5, 1.0, 2.0, 4.0 };

    public void SetTimeScale(double scale)
    {
        if (scale <= 0.0)
            throw new ArgumentOutOfRangeException(nameof(scale), "TimeScale must be positive.");
        TimeScale = Math.Clamp(scale, 0.25, 8.0);
    }

    public int Advance(double realDeltaSeconds, Action<double> onFixedStep)
    {
        if (IsPaused || realDeltaSeconds <= 0.0)
            return 0;

        var clampedReal = Math.Min(realDeltaSeconds, 0.25);
        _accumulator += clampedReal * TimeScale;

        int executed = 0;
        while (_accumulator >= FixedDeltaSec && executed < MaxTicksPerFrame)
        {
            _accumulator -= FixedDeltaSec;
            ElapsedSimSeconds += FixedDeltaSec;
            TickCount++;
            onFixedStep(FixedDeltaSec);
            executed++;
        }

        return executed;
    }
}
