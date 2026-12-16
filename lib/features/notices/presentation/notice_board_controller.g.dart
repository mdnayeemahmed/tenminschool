// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_board_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeBoardController)
const noticeBoardControllerProvider = NoticeBoardControllerProvider._();

final class NoticeBoardControllerProvider
    extends $AsyncNotifierProvider<NoticeBoardController, NoticeBoardState> {
  const NoticeBoardControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeBoardControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeBoardControllerHash();

  @$internal
  @override
  NoticeBoardController create() => NoticeBoardController();
}

String _$noticeBoardControllerHash() =>
    r'3234e8ebb17996eceee6874e56847276cff01b72';

abstract class _$NoticeBoardController
    extends $AsyncNotifier<NoticeBoardState> {
  FutureOr<NoticeBoardState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref as $Ref<AsyncValue<NoticeBoardState>, NoticeBoardState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeBoardState>, NoticeBoardState>,
              AsyncValue<NoticeBoardState>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
