.PHONY: android ios emulator clean

# 안드로이드 에뮬레이터에서 실행
android:
	@echo "🚀 안드로이드 앱 실행 중..."
	flutter run

# 에뮬레이터 시작
emulator:
	@echo "📱 에뮬레이터 시작 중..."
	emulator -avd Medium_Phone_API_36.0 &

# iOS 시뮬레이터에서 실행  
ios:
	@echo "🍎 iOS 앱 실행 중..."
	flutter run -d ios

# 클린 빌드
clean:
	@echo "🧹 클린 빌드 중..."
	flutter clean && flutter pub get

# 앱 아이콘 재생성
icons:
	@echo "🎨 앱 아이콘 재생성 중..."
	flutter pub run flutter_launcher_icons
