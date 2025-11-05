#!/bin/bash
# Phase 1 Code Review Script
# This script helps identify code that may need updates after Phase 1 security updates

echo "=========================================="
echo "Phase 1 Security Updates - Code Review"
echo "=========================================="
echo ""

cd "$(dirname "$0")"

echo "🔍 Searching for potential breaking changes..."
echo ""

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# Guava deprecated methods
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. Checking for Guava deprecated methods..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "Searching for Objects.firstNonNull (removed in Guava 33):"
if grep -rn "Objects\.firstNonNull" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of Objects.firstNonNull${NC}"
    echo "   Replace with: MoreObjects.firstNonNull()"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

echo ""
echo "Searching for Files.toString (removed in Guava 33):"
if grep -rn "Files\.toString" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of Files.toString${NC}"
    echo "   Replace with: Files.asCharSource(file, charset).read()"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

echo ""
echo "Searching for CharMatcher.WHITESPACE (changed to method):"
if grep -rn "CharMatcher\.WHITESPACE" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of CharMatcher.WHITESPACE${NC}"
    echo "   Replace with: CharMatcher.whitespace()"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

echo ""
echo "Searching for CharMatcher.DIGIT (changed to method):"
if grep -rn "CharMatcher\.DIGIT" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of CharMatcher.DIGIT${NC}"
    echo "   Replace with: CharMatcher.digit()"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

# Jackson configuration changes
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "2. Checking for Jackson deprecated APIs..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "Searching for DeserializationConfig.Feature (deprecated in Jackson 2.17):"
if grep -rn "DeserializationConfig\.Feature" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of DeserializationConfig.Feature${NC}"
    echo "   Replace with: DeserializationFeature"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

echo ""
echo "Searching for SerializationConfig.Feature (deprecated in Jackson 2.17):"
if grep -rn "SerializationConfig\.Feature" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of SerializationConfig.Feature${NC}"
    echo "   Replace with: SerializationFeature"
else
    echo -e "${GREEN}✓ No usage found${NC}"
fi

# Log4j checks
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "3. Checking Log4j configuration..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "Searching for Log4j configuration files:"
LOG4J_CONFIGS=$(find FishificationFX/ -name "log4j*.xml" -o -name "log4j*.properties" 2>/dev/null)
if [ -n "$LOG4J_CONFIGS" ]; then
    echo -e "${GREEN}✓ Found Log4j configuration files:${NC}"
    echo "$LOG4J_CONFIGS"
    echo "   Please review these files for compatibility with Log4j 2.22.0"
else
    echo -e "${YELLOW}⚠️  No Log4j configuration files found${NC}"
    echo "   Log4j may be using default configuration"
fi

# HttpClient checks
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "4. Checking HttpClient usage..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

echo ""
echo "Searching for HttpClient initialization:"
if grep -rn "new DefaultHttpClient" FishificationFX/src/ 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Found usage of DefaultHttpClient (deprecated)${NC}"
    echo "   Consider using HttpClientBuilder.create().build()"
else
    echo -e "${GREEN}✓ No deprecated usage found${NC}"
fi

echo ""
echo "Searching for SSL/TLS configuration:"
if grep -rn "SSLContext\|TLS\|SSL" FishificationFX/src/ 2>/dev/null | head -5; then
    echo -e "${YELLOW}⚠️  Found SSL/TLS configuration${NC}"
    echo "   Please review for compatibility with HttpClient 4.5.14"
else
    echo -e "${GREEN}✓ No SSL/TLS configuration found${NC}"
fi

# Summary
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Summary"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Phase 1 security updates applied:"
echo "  ✓ Log4j 2.0-beta8 → 2.22.0"
echo "  ✓ Jackson 2.0.0 → 2.17.0"
echo "  ✓ HttpClient 4.2.2 → 4.5.14"
echo "  ✓ Guava 11.0.2 → 33.0.0-jre"
echo ""
echo "Next steps:"
echo "  1. Review any warnings shown above"
echo "  2. Update code as needed (see MIGRATION_GUIDE.md)"
echo "  3. Run: mvn clean test"
echo "  4. Run: mvn dependency-check:check"
echo "  5. Test the application manually"
echo ""
echo "For detailed migration instructions, see:"
echo "  - MIGRATION_GUIDE.md (general guide)"
echo "  - PHASE1_COMPLETION_REPORT.md (Phase 1 details)"
echo ""
echo "=========================================="
