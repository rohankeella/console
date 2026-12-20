namespace UniPlay.InputEngine;

/// <summary>
/// Radial stick deadzone and rescaling utilities.
/// </summary>
public static class DeadzoneFilter
{
    public static (float X, float Y) ApplyRadial(short rawX, short rawY, float deadzone = 0.08f)
    {
        float nx = rawX < 0 ? rawX / 32768f : rawX / 32767f;
        float ny = rawY < 0 ? rawY / 32768f : rawY / 32767f;

        float magnitude = MathF.Sqrt(nx * nx + ny * ny);
        if (magnitude <= deadzone || magnitude <= 1e-6f)
        {
            return (0f, 0f);
        }

        float clampedMag = MathF.Min(magnitude, 1f);
        float rescaled = (clampedMag - deadzone) / (1f - deadzone);
        float scale = rescaled / magnitude;
        return (Math.Clamp(nx * scale, -1f, 1f), Math.Clamp(ny * scale, -1f, 1f));
    }

    public static short ToInt16(float normalized)
    {
        float clamped = Math.Clamp(normalized, -1f, 1f);
        return clamped >= 0f
            ? (short)MathF.Round(clamped * 32767f)
            : (short)MathF.Round(clamped * 32768f);
    }
}
