pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Pipewire

// Shared state for the default speaker and mic, so every widget shows the same thing
Singleton {
  id: root

  readonly property real maxVolume: 1.5

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var source: Pipewire.defaultAudioSource

  readonly property real sinkVolume: sink?.audio?.volume ?? 0
  readonly property bool sinkMuted: sink?.audio?.muted ?? false
  readonly property string sinkIcon: volumeIcon(sinkVolume, sinkMuted)

  readonly property real sourceVolume: source?.audio?.volume ?? 0
  readonly property bool sourceMuted: source?.audio?.muted ?? false
  readonly property string sourceIcon: micIcon(sourceMuted)

  // Links that carry sound into an app from a mic (not from a speaker's monitor)
  readonly property var micLinks: (Pipewire.linkGroups?.values ?? []).filter(group =>
    group?.target?.isStream && group.source && !group.source.isSink && !group.source.isStream)
  readonly property bool micInUse: micLinks?.some(group => group?.state === PwLinkState.Active) ?? false

  // Asks the pop-up to open, for when nothing changes (e.g. lowering from 0%)
  signal osdRequested(mic: bool)

  function changeSinkVolume(delta: real): void {
    if (!sink?.audio) return;
    const target = Math.round((sink.audio.volume + delta) * 100) / 100;
    sink.audio.volume = Math.max(0, Math.min(maxVolume, target));
    osdRequested(false);
  }

  function toggleSinkMute(): void {
    if (!sink?.audio) return;
    sink.audio.muted = !sink.audio.muted;
    osdRequested(false);
  }

  function toggleSourceMute(): void {
    if (!source?.audio) return;
    source.audio.muted = !source.audio.muted;
    osdRequested(true);
  }

  function volumeIcon(volume: real, muted: bool): string {
    if (muted) return "volume_off";
    if (volume < 0.005) return "volume_mute"; // shown as 0%
    if (volume < 0.5) return "volume_down";
    return "volume_up";
  }

  function micIcon(muted: bool): string {
    return muted ? "mic_off" : "mic";
  }

  PwObjectTracker {
    objects: [root.sink, root.source, ...(root.micLinks ?? [])].filter(object => object)
  }
}
