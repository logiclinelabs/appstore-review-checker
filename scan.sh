#!/bin/bash
# App Store Review Checker — Full Scan
# Usage: bash scan.sh /path/to/project

PROJECT_DIR="$1"
if [ -z "$PROJECT_DIR" ]; then echo "ERROR: provide project directory"; exit 1; fi
cd "$PROJECT_DIR" || exit 1

echo "=== PROJECT_STRUCTURE ==="
find . -maxdepth 6 \( -name "*.swift" -o -name "Info.plist" -o -name "*.entitlements" -o -name "*.xcprivacy" -o -name "*.xcodeproj" \) 2>/dev/null | grep -v "build/\|Pods/\|SourcePackages/" | head -200

echo "=== FEATURE_DETECTION ==="
echo -n "HAS_AUTH="; grep -rl "signIn\|login\|createAccount\|Auth\.\|ASAuthorizationController\|SignInWithApple\|password.*field\|FirebaseAuth\|supabase.*auth" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_IAP="; grep -rl "StoreKit\|SKProduct\|Product\.\|purchase\|SKPayment\|Transaction\|subscription\|InAppPurchase" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_UGC="; grep -rl "UIImagePickerController\|PHPicker\|camera.*upload\|post.*comment\|UITextView.*send\|user.*content\|upload.*image" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_HEALTH="; grep -rl "HealthKit\|HKHealthStore\|HKObjectType" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_LOCATION="; grep -rl "CLLocationManager\|CoreLocation\|requestWhenInUse\|requestAlways" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_PUSH="; grep -rl "UNUserNotificationCenter\|registerForRemoteNotifications\|APNs" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_AI="; grep -rl "CoreML\|CreateML\|OpenAI\|GPT\|LLM\|generative\|ChatCompletion\|anthropic" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_THIRD_PARTY_LOGIN="; grep -rl "GoogleSignIn\|GIDSignIn\|FacebookLogin\|FBLoginButton\|LoginManager\|TwitterLogin\|OAuthSwift" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1
echo -n "HAS_SUBSCRIPTIONS="; grep -rl "auto-renew\|subscription\|recurring\|SubscriptionStoreView\|subscriptionGroup" --include="*.swift" . 2>/dev/null | grep -v build/ | head -1

echo "=== ENTITLEMENTS ==="
ENTITLEMENTS=$(find . -name "*.entitlements" -not -path "*/build/*" -not -path "*/Pods/*" 2>/dev/null)
echo "FILES: $ENTITLEMENTS"
for ENT in $ENTITLEMENTS; do echo "--- $ENT ---"; cat "$ENT"; done

echo "=== PLIST ==="
PLIST=$(find . -name "Info.plist" -not -path "*/Pods/*" -not -path "*/build/*" -not -path "*/SourcePackages/*" | head -1)
echo "FILE: $PLIST"
if [ -n "$PLIST" ]; then cat "$PLIST" 2>/dev/null; fi

echo "=== XCPRIVACY ==="
find . -name "*.xcprivacy" 2>/dev/null | grep -v "build/\|Pods/\|SourcePackages/"

echo "=== SECTION_1_SAFETY ==="
echo "--- 1.1_OBJECTIONABLE ---"
grep -rni "nsfw\|explicit\|adult\|porn\|xxx\|violence\|gore" --include="*.swift" . 2>/dev/null | grep -v build/ | grep -v "adult.*volunteer\|adult.*patient\|adult.*dose" | head -5
echo "--- 1.3_KIDS ---"
grep -rni "childDirected\|kidsCategory\|COPPA" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3

echo "=== SECTION_2_PERFORMANCE ==="
echo "--- 2.1_DEBUG_URLS ---"
grep -rn "localhost\|127\.0\.0\.1\|staging\.\|\.test\." --include="*.swift" . 2>/dev/null | grep -v build/ | grep -v "#if DEBUG" | head -10
echo "--- 2.2_BETA_LABELS ---"
grep -rni "beta\|testflight\|coming soon\|under construction\|not yet available\|work in progress" --include="*.swift" . 2>/dev/null | grep -v "build/\|#if DEBUG\|test.*case\|test.*func\|XCTest" | head -10
echo "--- 2.5_CRASH_RISK ---"
echo -n "FORCE_TRY="; grep -rn "try!" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "THREAD_SLEEP="; grep -rn "DispatchQueue.main.sync\|Thread.sleep" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo "FORCE_TRY_FILES:"
grep -rn "try!" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5

echo "=== SECTION_3_BUSINESS ==="
echo "--- 3.1.1_THIRD_PARTY_PAYMENT ---"
grep -rni "stripe\|paypal\|braintree\|razorpay\|paddle" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3
echo "--- 3.1.2_SUBSCRIPTION_TERMS ---"
grep -rni "free trial\|try free\|start free\|introductory\|intro offer" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5
echo "--- 3.1.2_MANAGE_SUBSCRIPTIONS ---"
grep -rni "itms-apps.*manage-subscriptions\|manageSubscriptions\|showManageSubscriptions\|AppStore.showManageSubscriptions\|apps.apple.com/account/subscriptions" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3
echo "--- 3.1.2_EULA_TERMS ---"
grep -rni "eula\|terms of service\|terms of use\|termsOfService\|termsOfUse" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5
echo "--- 3.1.3_RESTORE_PURCHASES ---"
grep -rni "restore.*purchase\|restorePurchases\|restoreCompletedTransactions\|AppStore.sync" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5

echo "=== SECTION_4_DESIGN ==="
echo -n "VIEWS_COUNT="; grep -rn "class.*:.*UIViewController\|struct.*:.*View " --include="*.swift" . 2>/dev/null | grep -v "build/\|Preview\|test\|Test" | wc -l | tr -d ' '
echo -n "WEBVIEW_COUNT="; grep -rn "WKWebView\|UIWebView\|WebView" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "ACCESSIBILITY="; grep -rni "accessibilityLabel\|accessibilityHint\|accessibilityValue\|isAccessibilityElement" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "DYNAMIC_TYPE="; grep -rni "preferredFont\|UIFontMetrics\|DynamicTypeSize\|dynamicTypeSize\|textStyle" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo "--- 4.8_SIWA ---"
echo -n "HAS_SIWA="; grep -rni "ASAuthorization\|SignInWithApple\|AuthenticationServices\|SignInWithAppleButton" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '

echo "=== SECTION_5_LEGAL ==="
echo "--- 5.1.1_PRIVACY_POLICY ---"
grep -rni "privacy.*policy\|privacyPolicy\|privacy_policy" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3
echo "--- 5.1.1_ACCOUNT_DELETION ---"
echo -n "ACCOUNT_CREATE="; grep -rni "createUser\|signUp\|register\|createAccount" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "ACCOUNT_DELETE="; grep -rni "deleteAccount\|delete.*account\|removeAccount\|deleteUser" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo "--- 5.1.2_TRACKING ---"
echo -n "TRACKING_SDKS="; grep -rni "Firebase\|Amplitude\|Mixpanel\|Segment\|Adjust\|AppsFlyer\|Branch\|IDFA\|advertisingIdentifier" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "HAS_ATT="; grep -rni "ATTrackingManager\|requestTrackingAuthorization" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo "--- 5.1.2_AI_DISCLOSURE ---"
grep -rni "openai\|anthropic\|supabase\|claude\|llm\|api.*key.*ai\|edge.*function" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5
echo "--- 5.1.1_MEDICAL_DISCLAIMER ---"
grep -rni "consult.*doctor\|consult.*physician\|not.*substitute.*medical\|healthcare.*provider\|medical.*disclaimer\|professional.*advice\|educational.*purpose\|informational.*purpose" --include="*.swift" . 2>/dev/null | grep -v build/ | head -5

echo "=== SECTION_6_ADDITIONAL ==="
echo "--- 6.2_DEPRECATED ---"
grep -rni "UIWebView\|UIAlertView\|UIActionSheet" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3
echo "--- 6.5_SUPPORT_CONTACT ---"
grep -rni "support.*url\|contact.*us\|help.*center\|support@\|mailto:\|supportURL" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3
echo "--- 6.6_COMPETING_PLATFORMS ---"
grep -rni "android\|google play\|play store\|windows store\|samsung" --include="*.swift" . 2>/dev/null | grep -v "build/\|//\|test\|mock" | head -3
echo "--- 6.8_RATE_REVIEW ---"
grep -rni "requestReview\|SKStoreReviewController\|RequestReviewAction" --include="*.swift" . 2>/dev/null | grep -v build/ | head -3

echo "=== PERMISSION_APIS ==="
echo -n "CAMERA="; grep -rni "AVCaptureDevice\|AVCaptureSession" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "MICROPHONE="; grep -rni "AVAudioRecorder\|AVAudioSession.*record" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "PHOTOS="; grep -rni "PHPhotoLibrary\|PHAsset\|UIImagePickerController\|PHPicker" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "CONTACTS="; grep -rni "CNContactStore\|CNContact" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "CALENDARS="; grep -rni "EKEventStore\|EKEvent\|EventKit" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "BLUETOOTH="; grep -rni "CBCentralManager\|CBPeripheralManager\|CoreBluetooth" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "MOTION="; grep -rni "CMMotionManager\|CMPedometer\|CoreMotion" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "FACEID="; grep -rni "LAContext\|evaluatePolicy.*biometric" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "HEALTHKIT="; grep -rni "HKHealthStore\|HealthKit" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "LOCATION="; grep -rni "CLLocationManager\|requestWhenInUse\|requestAlways" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "NFC="; grep -rni "NFCReaderSession\|CoreNFC" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "SIRI="; grep -rni "INInteraction\|INIntent\|SiriKit\|AppIntents" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "LOCAL_NETWORK="; grep -rni "NWBrowser\|NetService\|Bonjour\|MultipeerConnectivity" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "SPEECH="; grep -rni "SFSpeechRecognizer" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '
echo -n "TRACKING="; grep -rni "ATTrackingManager\|advertisingIdentifier" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' '

echo "=== ENTITLEMENT_CROSS_REF ==="
ENTITLEMENTS=$(find . -name "*.entitlements" -not -path "*/build/*" -not -path "*/Pods/*" 2>/dev/null)
if [ -n "$ENTITLEMENTS" ]; then
  for CAP in \
    "aps-environment:UNUserNotificationCenter\|registerForRemoteNotifications" \
    "com.apple.developer.applesignin:ASAuthorizationAppleIDProvider\|SignInWithAppleButton" \
    "com.apple.developer.healthkit:HKHealthStore\|HealthKit" \
    "com.apple.developer.homekit:HMHomeManager\|HomeKit" \
    "com.apple.developer.icloud:CKContainer\|CloudKit\|NSUbiquitousKeyValueStore" \
    "com.apple.security.application-groups:UserDefaults.*suiteName\|appGroupIdentifier" \
    "com.apple.developer.in-app-payments:StoreKit\|SKPayment\|Product\.\|Transaction\." \
    "com.apple.developer.siri:INInteraction\|INIntent\|AppIntents" \
    "keychain-access-groups:kSecAttrAccessGroup\|KeychainAccess"; do
    ENT_KEY=$(echo "$CAP" | cut -d: -f1)
    CODE_PAT=$(echo "$CAP" | cut -d: -f2)
    ENT_HIT=$(grep -c "$ENT_KEY" $ENTITLEMENTS 2>/dev/null || echo 0)
    CODE_HIT=$(grep -rni "$CODE_PAT" --include="*.swift" . 2>/dev/null | grep -v build/ | wc -l | tr -d ' ')
    echo "ENT=$ENT_KEY DECLARED=$ENT_HIT CODE_USAGE=$CODE_HIT"
  done
else
  echo "NO_ENTITLEMENTS_FILE"
fi

echo "=== USAGE_DESCRIPTIONS ==="
PLIST=$(find . -name "Info.plist" -not -path "*/Pods/*" -not -path "*/build/*" -not -path "*/SourcePackages/*" | head -1)
if [ -n "$PLIST" ]; then
  grep "UsageDescription" "$PLIST" 2>/dev/null
else
  echo "NO_PLIST_FILE"
fi

echo "=== SCAN_COMPLETE ==="
