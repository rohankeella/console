using UniPlay.Communication;

namespace UniPlay.InputEngine;

public readonly record struct ProcessedInput(
    ushort Buttons,
    short LeftStickX,
    short LeftStickY,
    short RightStickX,
    short RightStickY,
    byte LeftTrigger,
    byte RightTrigger);

public sealed class InputProcessor
{
    private readonly float _deadzone;

    public InputProcessor(float deadzone = 0.08f)
    {
        _deadzone = Math.Clamp(deadzone, 0f, 0.9f);
    }

    public ProcessedInput Process(in RawInputState raw)
    {
        var (lx, ly) = DeadzoneFilter.ApplyRadial(raw.LeftStickX, raw.LeftStickY, _deadzone);
        var (rx, ry) = DeadzoneFilter.ApplyRadial(raw.RightStickX, raw.RightStickY, _deadzone);

        return new ProcessedInput(
            raw.Buttons,
            DeadzoneFilter.ToInt16(lx),
            DeadzoneFilter.ToInt16(ly),
            DeadzoneFilter.ToInt16(rx),
            DeadzoneFilter.ToInt16(ry),
            raw.LeftTrigger,
            raw.RightTrigger);
    }
}
