import 'package:flutter/widgets.dart';
import 'package:sunpay/pages/customer_service.dart';
import 'package:sunpay/pages/pin_code_verify.dart';
import 'package:sunpay/utils/globals.dart';

/// PIN码强制认证, 用于解锁屏幕
/// 
/// 调用 [startListening] 开始监听应用生命周期, 使用 [setDuration]调整PIN验证的间隔时间,
/// 调用 [stopListening] 停止监听, 不再弹出验证页面
class LockScreenAuth {
  LockScreenAuth._();
  static final instance = LockScreenAuth._();

  bool _keepListen = false;
  bool _alreadyPopup = false;

  AppLifecycleListener? _lifecycleListener;
  Duration _duration = const Duration(seconds: 1);
  DateTime? _lastVerifiedDate;
  OverlayEntry? _overlay;
  OverlayEntry? _customerServiceOverlay;

  void startListening() {
    _keepListen = true;
    _lifecycleListener ??= AppLifecycleListener(
      onResume: _onResume,
    );
  }

  void setDuration(Duration duration) {
    _duration = duration;
  }

  _onResume() {
    if (!_keepListen) {
      return;
    }
    if (_alreadyPopup) {
      return;
    }
    if (_lastVerifiedDate != null && 
        _lastVerifiedDate!.isAfter(DateTime.now().subtract(_duration))
    ) {
      return;
    }
    final overlayState = rootNavigatorKey.currentState!.overlay!;
    _overlay = OverlayEntry(
      builder: (_) {
        return PinCodeVerifyView(
          contentView: const DefaultPinCodeContentView(),
          force: true,
          dismissWhenForceVerified: _dismiss,
        );
      }
    );
    overlayState.insert(_overlay!);
    _alreadyPopup = true;
  }

  void _dismiss() {
    _overlay?.remove();
    _overlay = null;
    _alreadyPopup = false;
    _lastVerifiedDate = DateTime.now();
  }

  void stopListening() {
    _overlay?.remove();
    _overlay = null;
    _alreadyPopup = false;
    _lastVerifiedDate = null;
    _keepListen = false;
    if (_lifecycleListener != null) {
      _lifecycleListener!.binding.removeObserver(_lifecycleListener!);
      _lifecycleListener = null;
    }
  }

  void showCustomerServicer() {
    _customerServiceOverlay ??= OverlayEntry(
      builder: (_) {
        return const CustomerServicePage(attachedLockScreen: true,);
      }
    );
    final overlayState = rootNavigatorKey.currentState!.overlay!;
    overlayState.insert(_customerServiceOverlay!);
  }

  void removeCustomerService() {
    _customerServiceOverlay?.remove();
  }
}