# natumori store release reference

Start with the organization’s [Android and iOS store release runbook](https://github.com/shokiogawa/company/blob/e8354491f0184955431b29aa36e696ebc2ad76d4/ai-business/organization/mobile-store-release-runbook.md). To configure a new app or reproduce the protected build handoff, use the [private delivery setup template](https://github.com/shokiogawa/company/blob/e8354491f0184955431b29aa36e696ebc2ad76d4/ai-business/organization/mobile-private-delivery-setup.md).

## App-specific configuration

| Item | Android | iOS |
| --- | --- | --- |
| Identifier to match in the store | `com.shokiogawa.focusapp` | `com.shokiogawa.focusapp` |
| Dedicated signing branch | `store-signing/natumori-android` | `ios-signing/natumori-store` |
| Protected environment | `natumori-android-signing` | `natumori-ios-signing` |
| Deliverable | Signed AAB | App Store-signed IPA |
| Signing inputs scope | Existing Android repository signing secrets; delivery token is Android environment-only | Certificate, certificate password, profile, and delivery token are iOS environment-only |

1. Lock the source commit and version. Android must have a new versionCode relative to applicable previous Play and Firebase versions. iOS must use an unused build number for its intended store version and meet the current Xcode/SDK requirements.
2. Check the dedicated workflow and approve its environment as the owner. Firebase test distribution, the unsigned iOS check, and an old verification-only AAB run do not produce files for submission.
3. GitHub Actions signs and validates the candidate and hands it off as a draft Release asset in the **private owner-only delivery repository**, never in this repository. Verify package or bundle ID, version, signature, approved BGM, and the delivered asset's size and SHA-256. Check that the owner can retrieve the actual AAB or IPA.
4. Play Console and App Store Connect are separate. Upload, submit for review, and publish only after the approval for the respective step. Updating this README or approving the protected signing job does not upload to either store.

Do not commit signing files, credentials, private audio, or generated packages. See the linked organization checklist and natumori release ticket for progress and approval evidence.
