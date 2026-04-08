import 'package:flutter/material.dart';
import 'package:webinar/app/providers/user_provider.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/data/api_public_data.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/locator.dart';

class FamilySafety {
  static const int _adultUnlockMinutes = 10;
  static const int _safetyReminderHours = 24;

  static Future<bool> isChildAccount() async {
    final bool? stored = await AppData.getChildAccountOverride();
    if (stored != null) {
      return stored;
    }

    return locator<UserProvider>().profile?.roleName == PublicData.userRole;
  }

  static Future<void> setChildAccount(bool value) async {
    await AppData.saveChildAccountOverride(value);
  }

  static Future<bool> isSocialEnabled() async {
    final bool? stored = await AppData.getFamilySocialEnabled();
    if (stored != null) {
      return stored;
    }

    return false;
  }

  static Future<void> setSocialEnabled(bool value) async {
    await AppData.saveFamilySocialEnabled(value);
  }

  static Future<bool> hasAdultPin() async {
    final String pin = await AppData.getAdultPin();
    return pin.isNotEmpty;
  }

  static Future<void> setAdultPin(String pin) async {
    await AppData.saveAdultPin(pin);
  }

  static Future<bool> isAdultUnlocked() async {
    final int unlockUntil = await AppData.getAdultUnlockUntil();
    return unlockUntil > DateTime.now().millisecondsSinceEpoch;
  }

  static Future<void> setAdultUnlockedNow() async {
    final int unlockUntil = DateTime.now()
        .add(const Duration(minutes: _adultUnlockMinutes))
        .millisecondsSinceEpoch;
    await AppData.saveAdultUnlockUntil(unlockUntil);
  }

  static Future<bool> requestAdultApproval() async {
    return await _ensureAdultUnlocked();
  }

  static Future<bool> changeParentPin() async {
    if (await hasAdultPin()) {
      final bool verified = await _showEnterPinSheet();
      if (!verified) {
        return false;
      }
    }

    return await _showCreatePinSheet();
  }

  static Future<bool> ensureAllowedForSocialAction({
    bool isPublicFeature = false,
    bool requireAdultApproval = true,
  }) async {
    final bool childAccount = await isChildAccount();
    if (!childAccount) {
      return true;
    }

    if (isPublicFeature) {
      await _showInfoSheet(
        title: appText.publicSocialBlockedTitle,
        body: appText.publicSocialBlockedBody,
      );
      return false;
    }

    final bool socialEnabled = await isSocialEnabled();
    if (!socialEnabled) {
      await _showInfoSheet(
        title: appText.socialBlockedTitle,
        body: appText.socialBlockedBody,
      );
      return false;
    }

    final bool safetyOk = await _showSafetyReminderIfNeeded();
    if (!safetyOk) {
      return false;
    }

    if (requireAdultApproval) {
      return await _ensureAdultUnlocked();
    }

    return true;
  }

  static Future<bool> shouldShowBlockedBadge({
    required bool isPublicFeature,
  }) async {
    final bool childAccount = await isChildAccount();
    if (!childAccount) {
      return false;
    }

    if (isPublicFeature) {
      return true;
    }

    final bool socialEnabled = await isSocialEnabled();
    return !socialEnabled;
  }

  static Widget blockedBadge({String? label}) {
    return Container(
      padding: padding(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: purplePrimary().withOpacity(0.12),
        borderRadius: borderRadius(radius: 14),
        border: Border.all(color: purplePrimary().withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield, color: purplePrimary(), size: 14),
          space(0, width: 6),
          Text(
            label ?? appText.familySafety,
            style: style12Regular().copyWith(color: purplePrimary()),
          ),
        ],
      ),
    );
  }

  static Future<bool> _showSafetyReminderIfNeeded() async {
    final int lastSeen = await AppData.getSafetyReminderSeenAt();
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int diffHours = ((now - lastSeen) / (1000 * 60 * 60)).floor();

    if (lastSeen > 0 && diffHours < _safetyReminderHours) {
      return true;
    }

    final bool? res = await baseBottomSheet(
      child: Padding(
        padding: padding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            space(20),
            Text(
              appText.onlineSafetyTitle,
              style: style16Bold(),
            ),
            space(12),
            Text(
              appText.onlineSafetyBody,
              style: style14Regular().copyWith(color: greyA5),
            ),
            space(20),
            Row(
              children: [
                Expanded(
                  child: button(
                    onTap: () {
                      backRoute(arguments: false);
                    },
                    width: getSize().width,
                    height: 48,
                    text: appText.onlineSafetyBack,
                    bgColor: Colors.white,
                    textColor: purplePrimary(),
                    borderColor: purplePrimary(),
                  ),
                ),
                space(0, width: 12),
                Expanded(
                  child: button(
                    onTap: () {
                      backRoute(arguments: true);
                    },
                    width: getSize().width,
                    height: 48,
                    text: appText.onlineSafetyAcknowledge,
                    bgColor: purplePrimary(),
                    textColor: Colors.white,
                  ),
                ),
              ],
            ),
            space(18),
          ],
        ),
      ),
    );

    if (res == true) {
      await AppData.saveSafetyReminderSeenAt(now);
      return true;
    }

    return false;
  }

  static Future<bool> _ensureAdultUnlocked() async {
    if (await isAdultUnlocked()) {
      return true;
    }

    if (!await hasAdultPin()) {
      final bool created = await _showCreatePinSheet();
      if (!created) {
        return false;
      }
    }

    final bool verified = await _showEnterPinSheet();
    if (verified) {
      await setAdultUnlockedNow();
      return true;
    }

    return false;
  }

  static Future<bool> _showCreatePinSheet() async {
    final TextEditingController pinController = TextEditingController();
    final FocusNode pinNode = FocusNode();
    final TextEditingController confirmController = TextEditingController();
    final FocusNode confirmNode = FocusNode();
    bool isLoading = false;

    final bool? res = await baseBottomSheet(
      child: StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: padding(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                space(20),
                Text(
                  appText.createParentPin,
                  style: style16Bold(),
                ),
                space(14),
                input(
                  pinController,
                  pinNode,
                  appText.enterParentPin,
                  isBorder: true,
                  isNumber: true,
                  isPassword: true,
                  maxLength: 4,
                ),
                space(12),
                input(
                  confirmController,
                  confirmNode,
                  appText.confirmParentPin,
                  isBorder: true,
                  isNumber: true,
                  isPassword: true,
                  maxLength: 4,
                ),
                space(16),
                Center(
                  child: button(
                    onTap: () async {
                      if (isLoading) {
                        return;
                      }
                      if (pinController.text.trim().length != 4 ||
                          confirmController.text.trim().length != 4) {
                        showSnackBar(ErrorEnum.error, appText.pinInvalid);
                        return;
                      }
                      if (pinController.text.trim() !=
                          confirmController.text.trim()) {
                        showSnackBar(ErrorEnum.error, appText.pinMismatch);
                        return;
                      }

                      setState(() {
                        isLoading = true;
                      });

                      await setAdultPin(pinController.text.trim());

                      setState(() {
                        isLoading = false;
                      });

                      backRoute(arguments: true);
                    },
                    width: getSize().width,
                    height: 50,
                    text: appText.save,
                    bgColor: purplePrimary(),
                    textColor: Colors.white,
                    isLoading: isLoading,
                  ),
                ),
                space(18),
              ],
            ),
          );
        },
      ),
    );

    return res ?? false;
  }

  static Future<bool> _showEnterPinSheet() async {
    final TextEditingController pinController = TextEditingController();
    final FocusNode pinNode = FocusNode();
    bool isLoading = false;

    final String savedPin = await AppData.getAdultPin();

    final bool? res = await baseBottomSheet(
      child: StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: padding(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                space(20),
                Text(
                  appText.adultApprovalTitle,
                  style: style16Bold(),
                ),
                space(12),
                Text(
                  appText.adultApprovalDesc,
                  style: style14Regular().copyWith(color: greyA5),
                ),
                space(14),
                input(
                  pinController,
                  pinNode,
                  appText.enterParentPin,
                  isBorder: true,
                  isNumber: true,
                  isPassword: true,
                  maxLength: 4,
                ),
                space(16),
                Center(
                  child: button(
                    onTap: () async {
                      if (isLoading) {
                        return;
                      }

                      setState(() {
                        isLoading = true;
                      });

                      if (pinController.text.trim() != savedPin) {
                        setState(() {
                          isLoading = false;
                        });
                        showSnackBar(ErrorEnum.error, appText.pinInvalid);
                        return;
                      }

                      setState(() {
                        isLoading = false;
                      });

                      backRoute(arguments: true);
                    },
                    width: getSize().width,
                    height: 50,
                    text: appText.continue_,
                    bgColor: purplePrimary(),
                    textColor: Colors.white,
                    isLoading: isLoading,
                  ),
                ),
                space(18),
              ],
            ),
          );
        },
      ),
    );

    return res ?? false;
  }

  static Future<void> _showInfoSheet(
      {required String title, required String body}) async {
    await baseBottomSheet(
      child: Padding(
        padding: padding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            space(20),
            Text(
              title,
              style: style16Bold(),
            ),
            space(12),
            Text(
              body,
              style: style14Regular().copyWith(color: greyA5),
            ),
            space(16),
            button(
              onTap: backRoute,
              width: getSize().width,
              height: 48,
              text: appText.close,
              bgColor: purplePrimary(),
              textColor: Colors.white,
            ),
            space(18),
          ],
        ),
      ),
    );
  }
}
