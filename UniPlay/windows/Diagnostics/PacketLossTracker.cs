namespace UniPlay.Diagnostics;

public readonly record struct TelemetrySnapshot(
    long PacketsReceived,
    long PacketsDropped,
    ushort LastSequence);

/// <summary>
/// Tracks wrapping 16-bit sequence numbers to detect dropped or out-of-order UDP frames.
/// </summary>
public sealed class PacketLossTracker
{
    private bool _hasBaseline;
    private ushort _lastSequence;

    public long PacketsReceived { get; private set; }
    public long PacketsDropped { get; private set; }

    public void Record(ushort sequence)
    {
        PacketsReceived++;
        if (!_hasBaseline)
        {
            _hasBaseline = true;
            _lastSequence = sequence;
            return;
        }

        ushort delta = unchecked((ushort)(sequence - _lastSequence));
        if (delta > 1 && delta < 0x8000)
        {
            PacketsDropped += delta - 1;
        }

        if (delta > 0 && delta < 0x8000)
        {
            _lastSequence = sequence;
        }
    }

    public TelemetrySnapshot Snapshot() => new(PacketsReceived, PacketsDropped, _lastSequence);
}
