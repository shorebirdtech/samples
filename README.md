# 🐦 Shorebird Samples

Welcome to the **Shorebird Samples** repository! This is a collection of sample applications and demonstrations showcasing how to integrate and use [Shorebird](https://shorebird.dev) across various real-world Flutter architectures.

Shorebird provides instant over-the-air (OTA) updates for Flutter apps, allowing you to push code changes directly to users' devices without going through traditional app store review cycles.

## 🚀 The Samples

Below is a list of the available samples. Each directory contains a specific use case or architectural pattern.

| Sample | Description |
|---|---|
| [**Flavors**](./flavors) | Demonstrates how to configure Shorebird in a Flutter app that uses standard flavors. |
| [**Multi-Dimensional Flavors**](./multi_dimensional_flavors) | A more advanced setup showcasing Shorebird with multiple, multi-dimensional flavors on Android. |
| [**Add-to-App**](./add_to_app) | Shows how to seamlessly patch a Shorebird Flutter module embedded inside a native Android or iOS application. |
| [**Progressive Rollout Demo**](./progressive_rollout_demo) | Illustrates how to mitigate risk by performing percentage-based patch rollouts using Shorebird tracks. |
| [**Silent Push Patching**](./silent_push_patching) | Plover Air, a flights app that downloads a patch in the background when a data-only FCM message arrives, so the boarding-pass fix is there the first time the user opens the app (Android). |
| [**Shorebird Fintech Wallet**](./shorebird_fintech_wallet) | An enterprise-grade example of a logic-level hotfix using a decoupled Reactive Store + BLoC architecture. |
| [**Clear Skies**](./clear_skies) | A beautifully designed, premium weather application with dynamic glassmorphic UI. |
| [**Fastlane Demo**](./fastlane_demo) | Shows how to release and patch an iOS app from [fastlane](https://fastlane.tools/) with the `fastlane-plugin-shorebird` plugin. |
| [**Plume**](./plume) | 🛍️ A production-grade shopping app for live demos and client calls: ship a release with a real checkout bug, then fix it on stage with a patch. |
| [**Patch Rush**](./shorebird_runner) | 🎮 A fast-paced 3D endless runner arcade game for booth events. Dodge bugs, collect patches, keep flying! |

## 🛠 Getting Started

1. **Install Shorebird:** If you haven't already, install the Shorebird CLI by following the [getting started guide](https://docs.shorebird.dev/).
2. **Explore a Sample:** Navigate into any of the sample directories above.
3. **Read the Docs:** Each sample contains its own `README.md` with specific instructions on how to run and test it.

## 📚 Additional Resources

- [Official Shorebird Documentation](https://docs.shorebird.dev/)
- [Shorebird Website](https://shorebird.dev)
- [Discord Community](https://discord.gg/shorebird)

## 🤝 Contributing

We welcome contributions! If you have an interesting use case or architecture you'd like to demonstrate with Shorebird, feel free to open a Pull Request.
