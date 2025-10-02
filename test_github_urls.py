#!/usr/bin/env python3
"""
GitHub URL Tester for Phrase Packs
Tests if your GitHub raw URLs are accessible and valid JSON
"""

import requests
import json
import sys

def test_url(url, description):
    """Test if a URL is accessible and returns valid JSON"""
    try:
        print(f"Testing {description}...")
        response = requests.get(url, timeout=10)
        
        if response.status_code == 200:
            try:
                data = response.json()
                print(f"✅ {description}: SUCCESS")
                print(f"   Content type: {response.headers.get('content-type', 'unknown')}")
                print(f"   Content length: {len(response.content)} bytes")
                return True
            except json.JSONDecodeError as e:
                print(f"❌ {description}: INVALID JSON - {e}")
                return False
        else:
            print(f"❌ {description}: HTTP {response.status_code}")
            return False
            
    except requests.exceptions.RequestException as e:
        print(f"❌ {description}: REQUEST FAILED - {e}")
        return False

def main():
    # Replace 'mike14082025' with your actual GitHub username
    username = "thetzawlatt77-cell"
    base_url = f"https://raw.githubusercontent.com/{username}/phrasepacks/main"
    
    print("🚀 Testing GitHub Phrase Pack URLs")
    print("=" * 50)
    
    # Test version.json
    version_url = f"{base_url}/version.json"
    version_ok = test_url(version_url, "version.json")
    
    if version_ok:
        # Test restaurant.json
        restaurant_url = f"{base_url}/restaurant.json"
        restaurant_ok = test_url(restaurant_url, "restaurant.json")
        
        # Test a sample image
        image_url = f"{base_url}/images/coffee.png"
        image_ok = test_url(image_url, "coffee.png (image)")
        
        # Test a sample audio file
        audio_url = f"{base_url}/audio/coffee_vi.mp3"
        audio_ok = test_url(audio_url, "coffee_vi.mp3 (audio)")
        
        print("\n" + "=" * 50)
        print("📊 Test Results Summary:")
        print(f"   version.json: {'✅ PASS' if version_ok else '❌ FAIL'}")
        print(f"   restaurant.json: {'✅ PASS' if restaurant_ok else '❌ FAIL'}")
        print(f"   coffee.png: {'✅ PASS' if image_ok else '❌ FAIL'}")
        print(f"   coffee_vi.mp3: {'✅ PASS' if audio_ok else '❌ FAIL'}")
        
        if all([version_ok, restaurant_ok, image_ok, audio_ok]):
            print("\n🎉 All tests passed! Your GitHub setup is working correctly.")
            print("   You can now update your app's UpdateService with this base URL:")
            print(f"   {base_url}")
        else:
            print("\n⚠️  Some tests failed. Please check your GitHub repository setup.")
            print("   Make sure all files are uploaded and the repository is public.")
    else:
        print("\n❌ Version check failed. Please verify your GitHub repository exists and is public.")
        print(f"   Repository URL: https://github.com/{username}/phrasepacks")

if __name__ == "__main__":
    main()
