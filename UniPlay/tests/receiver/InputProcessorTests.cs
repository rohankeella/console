using UniPlay.Communication;
using UniPlay.Diagnostics;
using UniPlay.InputEngine;
using Xunit;

namespace UniPlay.Receiver.Tests;

public sealed class InputProcessorTests
{
    [Fact]
    public void Process_ZeroesValuesInsideRadialDeadzone()
    {
        var processor = new InputProcessor(deadzone: 0.10f);
        var raw = new RawInputState(1, 0, 1000, -1000, 0, 0, 0, 0);

        var processed = processor.Process(in raw);

        Assert.Equal((short)0, processed.LeftStickX);
        Assert.Equal((short)0, processed.LeftStickY);
    }

    [Fact]
    public void PacketLossTracker_DetectsSequenceGaps()
    {
        var tracker = new PacketLossTracker();
        tracker.Record(1);
        tracker.Record(2);
        tracker.Record(5);

        var snapshot = tracker.Snapshot();
        Assert.Equal(3, snapshot.PacketsReceived);
        Assert.Equal(2, snapshot.PacketsDropped);
        Assert.Equal((ushort)5, snapshot.LastSequence);
    }
}
