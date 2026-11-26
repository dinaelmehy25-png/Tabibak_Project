import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/storage/hive_service.dart';
import 'login_screen.dart';
import 'temp_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// نتيجة التحقق من الجلسة على السيرفر
enum _SessionCheck {
  ok, // الجلسة صالحة: الهوية والمستند والدور والموافقة مطابقين للسيرفر
  invalid, // الجلسة اتلغت فعلاً (حساب Auth اتحذف/اتعطّل، مستند ناقص أو
  // متلاعب فيه، دور اتغيّر، أو الموافقة مش true لأي دور)
  retry, // فشل مؤقت أو غامض (شبكة/إعداد/استجابة غير متوقعة):
  // منمسحش الجلسة، بنستنى إعادة المحاولة
}

/// ينضّف بقايا جلسة. بترجع true بس لو خروج Firebase ومسح الجلسة المحلية
/// الاتنين نجحوا. الاتنين بيتجرّبوا حتى لو واحد فشل (مسح الدور المحلي مهم
/// عشان مفيش دور قديم يفتح جلسة)، وفشل أي واحد بيرجّع false.
@visibleForTesting
Future<bool> endStaleSession({
  Future<void> Function()? signOut,
  Future<void> Function()? wipeLocal,
}) async {
  var ok = true;

  try {
    await (signOut ?? () => FirebaseAuth.instance.signOut())();
  } catch (e) {
    ok = false;
    debugPrint('splash signOut: $e');
  }

  try {
    await (wipeLocal ?? HiveService.logout)();
  } catch (e) {
    ok = false;
    debugPrint('splash HiveService.logout: $e');
  }

  return ok;
}

/// بيفتكر إن التنضيف لسه ناقص. لو خروج Firebase نجح لكن مسح Hive فشل (أو
/// العكس)، المحاولة اللي بعدها هتشوف user=null و role=null، فمن غير
/// [pending] كانت هتعدّي التنضيف وتكمّل كأن كل حاجة اتنضّفت.
@visibleForTesting
class StaleSessionCleaner {
  bool pending = false;

  /// بترجع true لو مفيش تنضيف مطلوب أو التنضيف نجح بالكامل.
  Future<bool> run({
    required bool hasUser,
    required bool hasRole,
    Future<void> Function()? signOut,
    Future<void> Function()? wipeLocal,
  }) async {
    if (!hasUser && !hasRole && !pending) return true;

    final ok = await endStaleSession(signOut: signOut, wipeLocal: wipeLocal);
    pending = !ok;
    return ok;
  }
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  bool _checkFailed = false;

  // الحركة شكل فقط، منطق الجلسة تحت زي ما هو
  // أول ~400ms الرمز بيكبر من حجمه على شاشة أندرويد لحجمه الكامل، وبعده
  // الاسم بيظهر
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: _LockupGeometry.introDuration,
  );
  late final Animation<double> _grow = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _word = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.4, 1.0),
  );
  bool _bgVisible = false;
  // true أول ما اللوجو المتحرك يتنقل لطبقة فوق الراوت
  bool _handedOff = false;

  final _cleaner = StaleSessionCleaner();

  /// حد أقصى لكل عملية شبكة عشان مفيش نت/سيرفر بطيء مايعلّقش الشاشة للأبد
  static const _networkTimeout = Duration(seconds: 10);

  @override
  void initState() {
    super.initState();

    _startIntroWhenSplashGone();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _bgVisible = true);
    });

    _navigateNext();
  }

  // MainActivity بيبلّغ لما شاشة أندرويد تختفي فعلًا، وساعتها بس التكبير
  // بيبدأ (قبلها كان بيشتغل مستخبي تحتها). مفيش انتظار زيادة: مؤقّت الـ3
  // ثواني تحت بيشتغل من البداية زي ما هو.
  static const _splashChannel = MethodChannel('tabibak/splash');
  static const _splashSafety = Duration(milliseconds: 1500);
  bool _introStarted = false;
  Timer? _splashSafetyTimer;

  void _startIntro() {
    _splashSafetyTimer?.cancel();
    if (_introStarted || !mounted) return;
    _introStarted = true;
    _intro.forward();
  }

  Future<void> _startIntroWhenSplashGone() async {
    // الإشارة موجودة بس على أندرويد 12+؛ أي منصة تانية (أو اختبار من غير
    // قناة) بتبدأ فورًا
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _startIntro();
      return;
    }
    _splashChannel.setMethodCallHandler((call) async {
      if (call.method == 'splashGone') _startIntro();
    });
    var pending = false;
    try {
      pending = await _splashChannel
          .invokeMethod<bool>('splashPending')
          .timeout(const Duration(milliseconds: 300)) ??
          false;
    } catch (_) {
      pending = false;
    }
    // شاشة النظام اختفت خلاص أو مفيش شاشة نظام (أندرويد أقدم من 12)
    if (!pending) {
      _startIntro();
      return;
    }
    // احتياطي: لو الإشارة متجتش
    _splashSafetyTimer = Timer(_splashSafety, _startIntro);
  }

  @override
  void dispose() {
    _splashSafetyTimer?.cancel();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _splashChannel.setMethodCallHandler(null);
    }
    _intro.dispose();
    super.dispose();
  }

  /// بتنقل لشاشة الدخول. اللوجو بيتحرك الأول لمكانه في طبقة فوق السبلاش
  /// (من غير شاشة الدخول)، ولما يستقر شاشة الدخول بتظهر تدريجيًا فوقه بنفس
  /// اللوجو في نفس المكان، فمفيش لوجوهين ولا خانات بتتقاطع معاه.
  /// مفيش تغيير في قرار الوجهة.
  void _goToLogin() {
    final overlay = Navigator.of(context).overlay;
    if (overlay == null) {
      Get.offAll(() => const LoginScreen());
      return;
    }
    final geo = _LockupGeometry.of(context);
    final route = ModalRoute.of(context);

    late final OverlayEntry entry;
    var removed = false;
    void removeEntry() {
      if (removed) return;
      removed = true;
      entry.remove();
    }

    entry = OverlayEntry(
      builder: (_) => _LockupTravel(
        geo: geo,
        onDone: (landed) {
          // لو حصل تنقل تاني أثناء الحركة (السبلاش مبقتش الصفحة الحالية)
          // منفرضش شاشة الدخول فوقه
          if (landed && mounted && (route?.isCurrent ?? true)) {
            Get.offAll(
                  () => const LoginScreen(),
              transition: Transition.fadeIn,
              duration: _LockupGeometry.reveal,
            );
            // نشيل الطبقة بعد ما الظهور يخلّص وشاشة الدخول ثابتة فوقها
            Future.delayed(_LockupGeometry.reveal * 2, removeEntry);
          } else {
            // الحركة اتقطعت (تفكيك الـNavigator): نشيل الطبقة بعد الفريم
            WidgetsBinding.instance.addPostFrameCallback((_) => removeEntry());
          }
        },
      ),
    );
    overlay.insert(entry);
    setState(() => _handedOff = true);
  }

  Future<void> _navigateNext() async {
    setState(() => _checkFailed = false);

    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    final role = HiveService.role;
    // لو تنضيف سابق ناقص منرجّعش الجلسة أبدًا: لازم يتكمّل الأول
    final remembered = !_cleaner.pending &&
        user != null &&
        role != null &&
        HiveService.remember;

    debugPrint('remembered = $remembered');

    // مسجّلة دخول + Remember me → نتحقق من الجلسة على السيرفر قبل الهوم
    if (remembered) {
      final check = await _sessionCheck(user, role);

      if (!mounted) return;

      if (check == _SessionCheck.ok) {
        // TODO(after-merge): Get.offAll(() => role.homeScreen);
        Get.offAll(() => TempHomeScreen(role: role));
        return;
      }

      if (check == _SessionCheck.retry) {
        // فشل مؤقت أو غامض: الجلسة بتفضل محفوظة، وبنوري رسالة مع زر
        // إعادة المحاولة بدل ما ندخّل الهوم بكاش قديم أو نمسح جلسة سليمة
        setState(() => _checkFailed = true);
        return;
      }
      // _SessionCheck.invalid → الجلسة اتلغت فعلاً: نظّفي وكملي لشاشة الدخول
    }

    // أي حالة تانية فيها بقايا جلسة (مستخدم من غير Remember me، دور محفوظ
    // من غير مستخدم، أو جلسة ثبت إنها ملغاة فوق) → نظّفي كل حاجة
    if (user != null || role != null || _cleaner.pending) {
      final cleaned = await _cleaner.run(
        hasUser: user != null,
        hasRole: role != null,
      );

      if (!mounted) return;

      if (!cleaned) {
        // خروج Firebase أو مسح الجلسة المحلية فشل: منكملش لشاشة الدخول كأن
        // الجلسة اتقفلت. بنعرض زر إعادة المحاولة، وإعادة المحاولة بتنضّف تاني.
        setState(() => _checkFailed = true);
        return;
      }
    }

    if (!mounted) return;

    _goToLogin();
  }

  /// تحقق صريح من السيرفر: تجديد توكن الهوية أولاً (بيكشف الحساب المحذوف
  /// أو المعطّل)، وبعده قراءة مستند المستخدم من السيرفر مباشرة مش من الكاش.
  Future<_SessionCheck> _sessionCheck(User user, UserRole cachedRole) async {
    // 1) تجديد التوكن بيجبر Firebase على التحقق إن الحساب لسه موجود ومفعّل
    String? token;
    try {
      token = await user.getIdToken(true).timeout(_networkTimeout);
    } on FirebaseAuthException catch (e) {
      debugPrint('splash getIdToken: ${e.code}');
      if (e.code == 'user-not-found' ||
          e.code == 'user-disabled' ||
          e.code == 'invalid-user-token') {
        return _SessionCheck.invalid; // الحساب اتحذف أو اتعطّل من Console
      }
      return _SessionCheck.retry; // network-request-failed وخلافه: مؤقت
    } on TimeoutException {
      return _SessionCheck.retry;
    } catch (_) {
      return _SessionCheck.retry;
    }

    // توكن فاضي استجابة غير متوقعة: منكملش للهوم وبنحافظ على الجلسة
    if (token == null) {
      debugPrint('splash getIdToken returned null');
      return _SessionCheck.retry;
    }

    // 2) قراءة من السيرفر صراحة: الكاش المحلي للـ Firestore ميرجعش هنا
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(const GetOptions(source: Source.server))
          .timeout(_networkTimeout);

      if (!snap.exists) return _SessionCheck.invalid; // المستند اتحذف

      final data = snap.data()!;

      // لازم المستند اللي اترجع يخص نفس الحساب المسجّل فعلاً
      if (data['uid'] != user.uid) return _SessionCheck.invalid;

      // الدور لازم يبقى نص معروف ومطابق للمحفوظ محليًا
      final freshRole =
      data['role'] is String ? UserRole.parse(data['role'] as String) : null;
      if (freshRole == null || freshRole != cachedRole) {
        return _SessionCheck.invalid;
      }

      // الموافقة شرط لأي دور، زي ما AuthCubit بيفرضها عند تسجيل الدخول:
      // مش bool true بالظبط → ممنوع استرجاع الجلسة
      if (data['isApproved'] is! bool || data['isApproved'] != true) {
        return _SessionCheck.invalid;
      }

      return _SessionCheck.ok;
    } on FirebaseException catch (e) {
      // unavailable / deadline-exceeded (شبكة) أو permission-denied (إعداد):
      // مفيش دليل إن الجلسة اتحذفت، فبنحافظ عليها ونستنى إعادة المحاولة
      debugPrint('splash users read: ${e.code}');
      return _SessionCheck.retry;
    } on TimeoutException {
      return _SessionCheck.retry;
    } catch (_) {
      return _SessionCheck.retry;
    }
  }

  @override
  Widget build(BuildContext context) {
    final geo = _LockupGeometry.of(context);

    return Scaffold(
      // نفس لون شاشة بداية أندرويد (splash_background) عشان مفيش قفزة
      backgroundColor: _LockupGeometry.nativeBg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            opacity: _bgVisible ? 1 : 0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            child: Image.asset(AppAssets.background, fit: BoxFit.cover),
          ),
          if (!_handedOff)
            AnimatedBuilder(
              animation: _intro,
              builder: (context, _) {
                final k = geo.nativeScale +
                    (geo.startScale - geo.nativeScale) * _grow.value;
                // مركز الرمز ثابت في منتصف الشاشة وهو بيكبر
                final top = geo.size.height / 2 -
                    (_LockupGeometry.markH * k) / 2;
                return Stack(
                  children: [
                    _lockup(k, top, geo.size.width, wordOpacity: _word),
                  ],
                );
              },
            ),
          // مش بتظهر غير لو التحقق فشل فشل مؤقت أو غامض
          if (_checkFailed)
            Positioned(
              left: 24,
              right: 24,
              top: geo.startTop + _LockupGeometry.logoH * geo.startScale + 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'تعذر التحقق من الجلسة حاليًا',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: _navigateNext,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// مقاسات ومكان اللوجو: بداية (منتصف الرمز = منتصف الشاشة، زي شاشة أندرويد)
/// ونهاية (مكان اللوجو في LoginScreen بنفس حساباتها).
class _LockupGeometry {
  _LockupGeometry._(this.size, this.nativeScale, this.startScale,
      this.startTop, this.endScale, this.endTop);

  static const nativeBg = Color(0xFFFDFEFE);

  // أبعاد tabibak_logo.png وأماكن الرمز والاسم جواه
  static const logoW = 456.0, logoH = 527.0;
  static const markLeft = 45.0, markW = 364.0, markH = 363.0;
  static const wordTop = 392.0, wordH = 135.0;

  // الرمز الكامل بعد ما يكبر: عرضه 172.7dp
  static const _startScale = 172.7 / markW;
  // الرمز على شاشة النظام (أندرويد 12+) على RMX3834 اتقاس ~21.1% من عرض
  // الشاشة. القياس من فيديو واحد، وممكن يختلف على موبايلات تانية
  static const nativeMarkFraction = 0.211;
  static const introDuration = Duration(milliseconds: 900);
  static const travel = Duration(milliseconds: 450);
  static const reveal = Duration(milliseconds: 300);

  final Size size;
  final double nativeScale, startScale, startTop, endScale, endTop;

  factory _LockupGeometry.of(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final safeTop = MediaQuery.of(context).padding.top;

    // نفس حسابات LoginScreen
    final isSmallWidth = size.width < 360;
    final isSmallHeight = size.height < 700;
    final topPadding = isSmallHeight ? 30.0 : 80.0;
    final boxH = isSmallHeight ? 100.0 : 152.0;
    final boxW = isSmallWidth ? 130.0 : 175.59;
    final endScale = math.min(boxW / logoW, boxH / logoH);
    // Image(contain) بتتوسّط جوه الصندوق
    final endTop = safeTop + topPadding + (boxH - logoH * endScale) / 2;

    final startTop = size.height / 2 - (markH * _startScale) / 2;
    // مش بنبدأ أكبر من الحجم الكامل
    final nativeScale =
    math.min(nativeMarkFraction * size.width / markW, _startScale);
    return _LockupGeometry._(
        size, nativeScale, _startScale, startTop, endScale, endTop);
  }
}

Widget _lockup(
    double k,
    double top,
    double screenWidth, {
      Animation<double>? wordOpacity,
    }) {
  // الرمز والاسم بيتقصّوا من نفس tabibak_logo.png الموجود (مفيش صور جديدة)
  Widget crop(double x, double y, double w, double h) {
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -x * k,
            top: -y * k,
            width: _LockupGeometry.logoW * k,
            height: _LockupGeometry.logoH * k,
            child: Image.asset(AppAssets.logo, fit: BoxFit.fill),
          ),
        ],
      ),
    );
  }

  final word = crop(
    0,
    _LockupGeometry.wordTop,
    _LockupGeometry.logoW,
    _LockupGeometry.wordH,
  );
  return Positioned(
    left: (screenWidth - _LockupGeometry.logoW * k) / 2,
    top: top,
    width: _LockupGeometry.logoW * k,
    height: _LockupGeometry.logoH * k,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: _LockupGeometry.markLeft * k,
          top: 0,
          width: _LockupGeometry.markW * k,
          height: _LockupGeometry.markH * k,
          child: crop(
            _LockupGeometry.markLeft,
            0,
            _LockupGeometry.markW,
            _LockupGeometry.markH,
          ),
        ),
        Positioned(
          left: 0,
          top: _LockupGeometry.wordTop * k,
          width: _LockupGeometry.logoW * k,
          height: _LockupGeometry.wordH * k,
          child: wordOpacity == null
              ? word
              : FadeTransition(
            opacity: CurvedAnimation(
              parent: wordOpacity,
              curve: Curves.easeOut,
            ),
            child: word,
          ),
        ),
      ],
    ),
  );
}

/// اللوجو المتحرك فوق الراوت: بيتحرك من مكان السبلاش لمكان لوجو الدخول
/// ويخلّص، وبعدها onDone بيرجّع لوجو الدخول الحقيقي.
class _LockupTravel extends StatefulWidget {
  const _LockupTravel({required this.geo, required this.onDone});

  final _LockupGeometry geo;
  final void Function(bool landed) onDone;

  @override
  State<_LockupTravel> createState() => _LockupTravelState();
}

class _LockupTravelState extends State<_LockupTravel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _LockupGeometry.travel,
  );

  bool _done = false;

  void _finish(bool landed) {
    if (_done) return;
    _done = true;
    widget.onDone(landed);
  }

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) _finish(true);
    });
  }

  @override
  void dispose() {
    // لو الـNavigator اتفكّ قبل ما الحركة تخلّص: بنبلّغ بدون انتقال
    if (!_done) {
      _done = true;
      final onDone = widget.onDone;
      WidgetsBinding.instance.addPostFrameCallback((_) => onDone(false));
    }
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.geo;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_c.value);
          final k = g.startScale + (g.endScale - g.startScale) * t;
          final top = g.startTop + (g.endTop - g.startTop) * t;
          return Stack(children: [_lockup(k, top, g.size.width)]);
        },
      ),
    );
  }
}
