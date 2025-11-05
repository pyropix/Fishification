# Package Review and Upgrade Recommendations

**Date:** November 5, 2025
**Project:** Fishification (JavaFX and Android Applications)

## Executive Summary

This codebase contains significantly outdated dependencies dating back to 2012-2013. Many packages have critical security vulnerabilities and are no longer maintained. A comprehensive upgrade is **strongly recommended** to improve security, stability, and maintainability.

---

## 1. FishificationFX (JavaFX Application)

### Critical Security Issues

#### ⚠️ Log4j (CRITICAL - CVE-2021-44228 "Log4Shell")
- **Current:** `2.0-beta8` (beta version from 2012)
- **Issue:** Vulnerable to the Log4Shell remote code execution vulnerability
- **Recommended:** `2.22.0` or later
- **Priority:** CRITICAL - Immediate upgrade required

#### ⚠️ Jackson (HIGH)
- **Current:** `2.0.0` (2012)
- **Issue:** Multiple CVEs including deserialization vulnerabilities
- **Recommended:** `2.17.0` or later
- **Priority:** HIGH

#### ⚠️ Apache HttpClient (HIGH)
- **Current:** `4.2.2` (2012)
- **Issue:** Multiple security vulnerabilities
- **Recommended:** `4.5.14` or later
- **Priority:** HIGH

#### ⚠️ Guava (MEDIUM-HIGH)
- **Current:** `11.0.2` (2012)
- **Issue:** Known vulnerabilities, missing modern features
- **Recommended:** `33.0.0-jre` or later
- **Priority:** MEDIUM-HIGH

### Outdated Dependencies

#### Core Libraries

| Dependency | Current | Recommended | Notes |
|------------|---------|-------------|-------|
| JavaFX | 2.2.3 | Use OpenJFX 21+ | JavaFX is now a separate project |
| JUnit | 4.10 | 5.10.1 | Consider migrating to JUnit 5 |
| Jersey (JAX-RS) | 1.12 | 3.1.5 | Jersey 1.x EOL, migrate to 3.x |
| Jetty | 7.6.2 | 11.0.19 or 12.0.5 | Version 7 is EOL |
| Google Guice | 3.0 | 7.0.0 | Major version updates available |
| Commons Configuration | 1.9 | 2.10.1 | Version 1.x is EOL |
| Servlet API | 2.5 | Use Jakarta EE 10 | Jakarta Servlet 6.0.0 |
| JSR305 | 1.3.9 | 3.0.2 | FindBugs annotations |
| JXL (Excel) | 2.6.10 | Consider Apache POI 5.2.5 | JXL is unmaintained |

#### Eclipse/EMF Dependencies (All from 2012)

| Dependency | Current | Recommended | Notes |
|------------|---------|-------------|-------|
| EMF Common | 2.8.0 | 2.35.0+ | Consider if still needed |
| EMF Ecore | 2.8.1 | 2.35.0+ | |
| EMF Ecore XMI | 2.8.0 | 2.35.0+ | |
| EMF Query | 1.2.100 | 1.13.0+ | |
| Eclipse OCL | 3.2.1 | 6.19.0+ | |
| Eclipse OSGi | 3.8.1 | 3.18.600+ | |

### Maven Plugins

| Plugin | Current | Recommended | Notes |
|--------|---------|-------------|-------|
| maven-compiler-plugin | 3.1 | 3.12.1 | Update for better Java support |
| javafx-maven-plugin | 2.0 (com.zenjava) | Use org.openjfx:javafx-maven-plugin 0.0.8 | Old plugin deprecated |
| findbugs-maven-plugin | 2.5.2 | Use SpotBugs 4.8.3 | FindBugs is EOL |
| maven-pmd-plugin | 3.0.1 | 3.21.2 | |
| sonar-maven-plugin | 2.1 | Use sonar-scanner 3.11+ | Plugin deprecated |

### Java Version
- **Current:** Java 7 (target/source: 1.7)
- **Recommended:** Java 17 LTS or Java 21 LTS
- **Notes:** Java 7 EOL since 2015; modern libraries require Java 11+

---

## 2. FishificationApp (Android Application)

### Critical Issues

#### ⚠️ Extremely Outdated Android Version
- **Current:** Android 4.0.1.2 (Ice Cream Sandwich, API 15)
- **Issue:** Released in 2011, no security updates since 2013
- **Recommended:** Migrate to modern Android development
- **Priority:** CRITICAL

#### ⚠️ Deprecated Build System
- **Current:** android-maven-plugin 3.6.1
- **Issue:** This plugin is deprecated and unmaintained
- **Recommended:** Migrate to Gradle build system
- **Priority:** CRITICAL

### Outdated Dependencies

| Dependency | Current | Issue | Recommendation |
|------------|---------|-------|----------------|
| Android SDK | 4.0.1.2 (API 15) | EOL, severe security issues | Target API 34+ (Android 14) |
| Support-v4 | r6 | Extremely outdated | Use AndroidX libraries |
| ActionBarSherlock | 4.2.0 | Deprecated since 2013 | Use native ActionBar or Material Components |

### Maven Plugins

| Plugin | Current | Recommended | Notes |
|--------|---------|-------------|-------|
| android-maven-plugin | 3.6.1 | N/A - Migrate to Gradle | Plugin is EOL |
| findbugs-maven-plugin | 2.5.2 | Use SpotBugs with Gradle | |
| maven-pmd-plugin | 3.0.1 | Use with Gradle if needed | |

---

## Upgrade Recommendations

### Priority 1: Security Critical (Immediate Action Required)

1. **Log4j Upgrade**
   - Upgrade from `2.0-beta8` to `2.22.0+`
   - This addresses the critical Log4Shell vulnerability

2. **Jackson Upgrade**
   - Upgrade from `2.0.0` to `2.17.0+`
   - Addresses multiple deserialization vulnerabilities

3. **HttpClient Upgrade**
   - Upgrade from `4.2.2` to `4.5.14+`
   - Addresses multiple security issues

### Priority 2: Major Framework Updates

1. **Android App Migration**
   - Migrate from Maven to Gradle build system
   - Update to modern Android (API 34+)
   - Replace deprecated libraries (ActionBarSherlock) with AndroidX
   - This is essentially a complete rewrite

2. **JavaFX Application**
   - Migrate from embedded JavaFX 2.2.3 to OpenJFX 21+
   - Update Java target to 17 or 21 (LTS versions)
   - Update Jetty from 7.x to 11.x or 12.x
   - Migrate Jersey from 1.x to 3.x

3. **Build Tool Updates**
   - Replace FindBugs with SpotBugs
   - Update all Maven plugins to latest versions
   - Consider SonarQube scanner instead of old sonar-maven-plugin

### Priority 3: Dependency Modernization

1. Update all remaining dependencies to current stable versions
2. Review and remove unused dependencies
3. Consider Jakarta EE migration for servlet/JAX-RS APIs
4. Evaluate if Eclipse/EMF dependencies are still needed

---

## Breaking Changes to Consider

### JavaFX Migration
- JavaFX is no longer bundled with JDK (since Java 11)
- Need to add OpenJFX as an explicit dependency
- Module system changes may require code updates

### Jersey 1.x → 3.x
- Package namespace change: `com.sun.jersey.*` → `org.glassfish.jersey.*`
- JAX-RS 3.0 uses Jakarta EE namespace
- API changes require code modifications

### Android Migration
- Complete rewrite of build configuration
- AndroidX namespace changes
- Modern Android architecture components
- Kotlin is now preferred language

### JUnit 4 → 5
- Different annotations (`@Test` remains, but imports change)
- Different assertion methods
- Different runner/extension mechanism

### Servlet API
- If migrating to Jakarta EE: `javax.servlet.*` → `jakarta.servlet.*`

---

## Recommended Approach

### Phase 1: Security Hotfixes (Immediate)
1. Update Log4j to 2.22.0+
2. Update Jackson to 2.17.0+
3. Update HttpClient to 4.5.14+
4. Update Guava to 33.0.0-jre+
5. Test thoroughly after each update

### Phase 2: Framework Updates (1-2 months)
1. Update Java to version 17 or 21
2. Migrate JavaFX to OpenJFX 21
3. Update Jetty to version 11 or 12
4. Update Jersey to version 3.x
5. Update all Maven plugins
6. Migrate from FindBugs to SpotBugs

### Phase 3: Android Modernization (2-4 months)
1. Create new Android project with Gradle
2. Migrate code to modern Android (API 34)
3. Replace ActionBarSherlock with Material Components
4. Update to AndroidX libraries
5. Consider Kotlin for new code

### Phase 4: Optional Improvements
1. Migrate to JUnit 5
2. Review and update Eclipse/EMF dependencies
3. Consider modern alternatives to legacy libraries
4. Implement dependency version management (BOM files)

---

## Additional Recommendations

1. **Dependency Management**
   - Use Maven BOM (Bill of Materials) for version consistency
   - Use `dependencyManagement` section in parent POM
   - Consider Maven Enforcer plugin to prevent vulnerable versions

2. **Security Scanning**
   - Integrate OWASP Dependency-Check plugin
   - Set up automated vulnerability scanning in CI/CD
   - Use Snyk or similar tools for continuous monitoring

3. **Testing**
   - Ensure comprehensive test coverage before upgrades
   - Create integration tests for critical paths
   - Use staging environment for validation

4. **Documentation**
   - Document breaking changes and migration steps
   - Update README with new build requirements
   - Create migration guide for team members

---

## Conclusion

This codebase requires significant updates to address critical security vulnerabilities and modernize the technology stack. The Log4j vulnerability alone poses a severe security risk and should be addressed immediately.

For the Android application, a complete migration to modern Android development practices using Gradle is recommended rather than attempting to update the current Maven-based build.

For the JavaFX application, a phased approach starting with security-critical updates, followed by framework modernization, will provide the best balance of risk mitigation and development effort.
