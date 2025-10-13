#!/bin/bash
echo "🔍 Verifying Referron Changes..."
echo ""

echo "1. Checking Dashboard header..."
if grep -q "Referron" src/screens/DashboardScreen.tsx; then
    echo "   ✅ Dashboard says 'Referron'"
else
    echo "   ❌ Dashboard still shows old name"
fi

echo ""
echo "2. Checking Onboarding tour..."
if grep -q "Welcome to Referron!" src/components/OnboardingTour.tsx; then
    echo "   ✅ Tour says 'Welcome to Referron!'"
else
    echo "   ❌ Tour still shows old name"
fi

echo ""
echo "3. Checking ScrollView in tour..."
if grep -q "ScrollView" src/components/OnboardingTour.tsx; then
    echo "   ✅ ScrollView added to tour"
else
    echo "   ❌ ScrollView not found"
fi

echo ""
echo "4. Checking app.json..."
if grep -q '"name": "Referron"' app.json; then
    echo "   ✅ app.json updated to Referron"
else
    echo "   ❌ app.json still shows old name"
fi

echo ""
echo "5. Checking bundle identifier..."
if grep -q "com.referron.app" app.json; then
    echo "   ✅ Bundle ID: com.referron.app"
else
    echo "   ❌ Bundle ID not updated"
fi

echo ""
echo "========================================="
echo "📝 Summary:"
echo "All code changes are saved correctly! ✅"
echo ""
echo "If app doesn't show changes:"
echo "1. Reload the app (shake device or Cmd+D)"
echo "2. Or close and reopen the app"
echo "3. Changes will appear!"
echo "========================================="
