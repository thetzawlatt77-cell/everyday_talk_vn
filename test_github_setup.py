#!/usr/bin/env python3
"""
GitHub Setup Test Script for Vietnam Phrasebook App
This script tests if all the GitHub raw URLs are accessible and working.
"""

import requests
import json
import sys
from urllib.parse import urljoin

# Configuration - UPDATE THESE VALUES
GITHUB_USERNAME = "thetzawlatt77-cell"  # Change this to your actual GitHub username
REPO_NAME = "phrasepacks"
BRANCH = "main"

# Base URL for GitHub raw content
BASE_URL = f"https://raw.githubusercontent.com/{GITHUB_USERNAME}/{REPO_NAME}/{BRANCH}"

def test_url(url, description):
    """Test if a URL is accessible"""
    try:
        response = requests.get(url, timeout=10)
        if response.status_code == 200:
            print(f"✅ {description}: {url}")
            return True
        else:
            print(f"❌ {description}: {url} (Status: {response.status_code})")
            return False
    except Exception as e:
        print(f"❌ {description}: {url} (Error: {e})")
        return False

def test_json_file(filename, description):
    """Test if a JSON file is accessible and valid"""
    url = f"{BASE_URL}/{filename}"
    try:
        response = requests.get(url, timeout=10)
        if response.status_code == 200:
            # Try to parse JSON
            try:
                data = response.json()
                print(f"✅ {description}: {url}")
                return True
            except json.JSONDecodeError:
                print(f"❌ {description}: {url} (Invalid JSON)")
                return False
        else:
            print(f"❌ {description}: {url} (Status: {response.status_code})")
            return False
    except Exception as e:
        print(f"❌ {description}: {url} (Error: {e})")
        return False

def main():
    print("🚀 Testing GitHub Setup for Vietnam Phrasebook App")
    print("=" * 60)
    print(f"Testing repository: {GITHUB_USERNAME}/{REPO_NAME}")
    print(f"Branch: {BRANCH}")
    print(f"Base URL: {BASE_URL}")
    print("=" * 60)
    
    if GITHUB_USERNAME == "mike14082025":
        print("\n⚠️  WARNING: Please update GITHUB_USERNAME in this script!")
        print("   Change 'mike14082025' to your actual GitHub username")
        return
    
    # Test JSON files
    print("\n📄 Testing JSON Files:")
    json_files = [
        ("version.json", "Version file"),
        ("restaurant.json", "Restaurant phrases"),
        ("shopping.json", "Shopping phrases"),
        ("transport.json", "Transport phrases"),
        ("emergency.json", "Emergency phrases"),
        ("greetings.json", "Greetings phrases"),
    ]
    
    json_success = 0
    for filename, description in json_files:
        if test_json_file(filename, description):
            json_success += 1
    
    # Test sample image files
    print("\n🖼️  Testing Sample Image Files:")
    sample_images = [
        "images/coffee.png",
        "images/shirt.png",
        "images/bus.png",
        "images/hospital.png",
        "images/hello.png",
    ]
    
    image_success = 0
    for image_path in sample_images:
        url = f"{BASE_URL}/{image_path}"
        if test_url(url, f"Image: {image_path}"):
            image_success += 1
    
    # Test sample audio files
    print("\n🔊 Testing Sample Audio Files:")
    sample_audio = [
        "audio/coffee_en.mp3",
        "audio/coffee_vi.mp3",
        "audio/coffee_my.mp3",
        "audio/shirt_en.mp3",
        "audio/hello_en.mp3",
    ]
    
    audio_success = 0
    for audio_path in sample_audio:
        url = f"{BASE_URL}/{audio_path}"
        if test_url(url, f"Audio: {audio_path}"):
            audio_success += 1
    
    # Summary
    print("\n" + "=" * 60)
    print("📊 Test Summary:")
    print(f"JSON Files: {json_success}/{len(json_files)} ✅")
    print(f"Sample Images: {image_success}/{len(sample_images)} ✅")
    print(f"Sample Audio: {image_success}/{len(sample_audio)} ✅")
    
    total_tests = len(json_files) + len(sample_images) + len(sample_audio)
    total_success = json_success + image_success + audio_success
    
    print(f"\nOverall: {total_success}/{total_tests} tests passed")
    
    if total_success == total_tests:
        print("\n🎉 All tests passed! Your GitHub setup is working correctly.")
        print("   You can now enable the update system in your app.")
    else:
        print(f"\n⚠️  {total_tests - total_success} tests failed.")
        print("   Please check your GitHub repository setup.")
    
    print("\n" + "=" * 60)
    print("📝 Next Steps:")
    print("1. Update UpdateService._baseUrl in your app")
    print("2. Uncomment the update code in UpdateService")
    print("3. Test 'Check for Updates' in the app settings")
    print("4. Verify new content appears in the app")

if __name__ == "__main__":
    main()
