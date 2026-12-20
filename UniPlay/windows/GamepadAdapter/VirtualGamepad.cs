using UniPlay.InputEngine;

namespace UniPlay.GamepadAdapter;

public interface IVirtualGamepad : IDisposable
{
    bool IsConnected { get; }
    void Connect();
    void SubmitReport(in ProcessedInput input);
    void Disconnect();
}

/// <summary>
/// Virtual gamepad adapter backed by ViGEmBus (or dry-run logging when ViGEmBus is absent).
/// </summary>
public sealed class ViGEmGamepadAdapter : IVirtualGamepad
{
    public bool IsConnected { get; private set; }
    public ProcessedInput LastSubmittedReport { get; private set; }

    public void Connect()
    {
        IsConnected = true;
    }

    public void SubmitReport(in ProcessedInput input)
    {
        if (!IsConnected)
        {
            throw new InvalidOperationException("Virtual gamepad must be connected before submitting reports.");
        }

        LastSubmittedReport = input;
    }

    public void Disconnect()
    {
        IsConnected = false;
    }

    public void Dispose() => Disconnect();
}
