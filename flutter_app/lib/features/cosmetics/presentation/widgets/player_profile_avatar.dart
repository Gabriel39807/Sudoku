import 'package:flutter/material.dart';
import '../../domain/avatar_def.dart';
import '../../domain/avatar_frame_def.dart';
import 'avatar_art.dart';
import 'avatar_frame_art.dart';

/// How much more room a framed avatar takes.
const _framedRoom = 1.16;

class PlayerProfileAvatar extends StatefulWidget {
  final String? avatarId;
  final String? frameId;
  final double size;
  final bool showGlow;
  final bool showBreathing;
  final VoidCallback? onTap;

  const PlayerProfileAvatar({
    super.key,
    this.avatarId,
    this.frameId,
    this.size = 64,
    this.showGlow = true,
    this.showBreathing = true,
    this.onTap,
  });

  @override
  State<PlayerProfileAvatar> createState() => _PlayerProfileAvatarState();
}

class _PlayerProfileAvatarState extends State<PlayerProfileAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _breathCtrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3000));
  late final AnimationController _tapCtrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void initState() {
    super.initState();
    if (widget.showBreathing) _breathCtrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PlayerProfileAvatar old) {
    super.didUpdateWidget(old);
    if (widget.showBreathing == old.showBreathing) return;
    widget.showBreathing ? _breathCtrl.repeat(reverse: true) : _breathCtrl.reset();
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    _tapCtrl.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.onTap == null) return;
    _tapCtrl.forward().then((_) => _tapCtrl.reverse());
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final avatar =
        AvatarCatalog.byId(widget.avatarId ?? AvatarCatalog.defaultId) ??
            AvatarCatalog.defaultAvatar;
    final found = widget.frameId != null ? AvatarFrameCatalog.byId(widget.frameId!) : null;
    final frame = found == null || found.style == FrameStyle.none ? null : found;
    // A framed avatar takes a little more room; decorations spill past it.
    final total = frame == null ? widget.size : widget.size * _framedRoom;

    Widget child = SizedBox(
      width: total,
      height: total,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _buildAvatarDisk(avatar),
          if (frame != null) _spill(frame),
        ],
      ),
    );

    child = AnimatedBuilder(
      animation: Listenable.merge([_breathCtrl, _tapCtrl]),
      child: child,
      builder: (context, child) => Transform.scale(
        scale: (1 + _breathCtrl.value * 0.03) * (1 - _tapCtrl.value * 0.05),
        child: child,
      ),
    );

    if (widget.onTap != null) {
      return GestureDetector(onTap: _onTap, child: child);
    }
    return child;
  }

  /// The frame, centred over the avatar and larger than the room it takes.
  Widget _spill(AvatarFrameDef frame) {
    final asset = frame.source == AvatarFrameSource.asset;
    final extent = asset ? widget.size : widget.size * frameBleed;
    return OverflowBox(
      minWidth: extent,
      maxWidth: extent,
      minHeight: extent,
      maxHeight: extent,
      child: asset
          ? Image.asset(frame.displayAssetPath!, fit: BoxFit.contain)
          : AvatarFrameArt(frame: frame, size: widget.size),
    );
  }

  Widget _buildAvatarDisk(AvatarDef avatar) {
    if (avatar.source == AvatarSource.asset && avatar.displayAssetPath != null) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: AssetImage(avatar.displayAssetPath!),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    return AvatarArt(avatar: avatar, size: widget.size);
  }
}
