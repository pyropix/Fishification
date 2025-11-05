# Migration Guide: Fishification Package Upgrades

## Overview

This guide provides step-by-step instructions for upgrading the Fishification project dependencies. The migration is divided into phases to minimize risk and allow for incremental testing.

---

## Prerequisites

- **Java 17 or 21 (LTS)** installed
- **Maven 3.8+** installed
- **Git** for version control
- Comprehensive test suite (recommended)
- Backup of current codebase

---

## Phase 1: Security Critical Updates (Immediate - 1-2 weeks)

### Step 1.1: Backup and Branch

```bash
git checkout -b upgrade/security-fixes
```

### Step 1.2: Update Log4j (CRITICAL)

**Current:** `2.0-beta8`
**Target:** `2.22.0`

1. Update `pom.xml`:
```xml
<version.log4j>2.22.0</version.log4j>
```

2. **Code Changes Required:**
   - Log4j 2.0-beta8 to 2.22.0 is mostly compatible
   - Check custom appender configurations
   - Review `log4j2.xml` configuration files

3. Test thoroughly:
```bash
mvn clean test
```

4. Verify logging still works correctly in all modules

### Step 1.3: Update Jackson

**Current:** `2.0.0`
**Target:** `2.17.0`

1. Update `pom.xml`:
```xml
<version.jackson>2.17.0</version.jackson>
```

2. **Code Changes Required:**

**Breaking Changes:**
- Package imports remain the same: `com.fasterxml.jackson.*`
- `ObjectMapper` API changes:
  - Old: `mapper.configure(Feature.X, value)`
  - New: Use specific features like `mapper.enable(DeserializationFeature.X)`

**Common Migration Issues:**

```java
// OLD (v2.0.0)
ObjectMapper mapper = new ObjectMapper();
mapper.configure(DeserializationConfig.Feature.FAIL_ON_UNKNOWN_PROPERTIES, false);

// NEW (v2.17.0)
ObjectMapper mapper = new ObjectMapper();
mapper.configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);
// OR
mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
```

3. Search and update all Jackson usage:
```bash
grep -r "ObjectMapper" src/
grep -r "DeserializationConfig" src/
```

4. Test JSON serialization/deserialization:
```bash
mvn clean test -Dtest=*Json*
```

### Step 1.4: Update Apache HttpClient

**Current:** `4.2.2`
**Target:** `4.5.14`

1. Update `pom.xml`:
```xml
<version.httpclient>4.5.14</version.httpclient>
```

2. **Code Changes Required:**
   - Most code should be compatible
   - Connection pooling API may have changed
   - SSL/TLS configuration updates recommended

3. Review HTTP client usage:
```bash
grep -r "HttpClient" src/
grep -r "CloseableHttpClient" src/
```

### Step 1.5: Update Guava

**Current:** `11.0.2`
**Target:** `33.0.0-jre`

1. Update `pom.xml`:
```xml
<version.guava>33.0.0-jre</version.guava>
```

2. **Code Changes Required:**

**Deprecated Methods (commonly used):**

```java
// Objects.firstNonNull() - REMOVED
// OLD:
String result = Objects.firstNonNull(value, "default");
// NEW:
String result = MoreObjects.firstNonNull(value, "default");

// Files.toString() - REMOVED
// OLD:
String content = Files.toString(file, Charset.forName("UTF-8"));
// NEW:
String content = Files.asCharSource(file, StandardCharsets.UTF_8).read();

// CharMatcher changes
// OLD:
CharMatcher.WHITESPACE
// NEW:
CharMatcher.whitespace()
```

3. Find and update deprecated Guava APIs:
```bash
grep -r "import com.google.common" src/
```

4. Test thoroughly:
```bash
mvn clean test
```

### Step 1.6: Testing and Validation

1. Run full test suite:
```bash
mvn clean verify
```

2. Manual testing checklist:
   - [ ] Application starts successfully
   - [ ] Logging works correctly
   - [ ] JSON serialization/deserialization works
   - [ ] HTTP requests work
   - [ ] No security warnings in logs

3. Commit changes:
```bash
git add .
git commit -m "Security fix: Update Log4j, Jackson, HttpClient, and Guava"
git push origin upgrade/security-fixes
```

---

## Phase 2: Java and JavaFX Upgrade (2-4 weeks)

### Step 2.1: Update Java Version

1. Update `pom.xml`:
```xml
<maven.compiler.source>17</maven.compiler.source>
<maven.compiler.target>17</maven.compiler.target>
```

2. Update compiler plugin:
```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <version>3.12.1</version>
    <configuration>
        <source>17</source>
        <target>17</target>
        <release>17</release>
    </configuration>
</plugin>
```

3. **Code Changes Required:**
   - Fix any Java 7 deprecated APIs
   - Update for-each loops and try-with-resources where applicable
   - Review diamond operator usage

### Step 2.2: Migrate to OpenJFX

**Current:** JavaFX 2.2.3 (embedded in JDK)
**Target:** OpenJFX 21

1. Remove old JavaFX dependency:
```xml
<!-- REMOVE THIS -->
<dependency>
    <groupId>com.oracle</groupId>
    <artifactId>javafx</artifactId>
    <version>${version.javafx}</version>
    <scope>system</scope>
    <systemPath>${java.home}/lib/jfxrt.jar</systemPath>
</dependency>
```

2. Add OpenJFX dependencies:
```xml
<version.javafx>21.0.1</version.javafx>

<dependency>
    <groupId>org.openjfx</groupId>
    <artifactId>javafx-controls</artifactId>
    <version>${version.javafx}</version>
</dependency>
<dependency>
    <groupId>org.openjfx</groupId>
    <artifactId>javafx-fxml</artifactId>
    <version>${version.javafx}</version>
</dependency>
<dependency>
    <groupId>org.openjfx</groupId>
    <artifactId>javafx-graphics</artifactId>
    <version>${version.javafx}</version>
</dependency>
```

3. Update JavaFX plugin:
```xml
<!-- REMOVE OLD PLUGIN -->
<plugin>
    <groupId>com.zenjava</groupId>
    <artifactId>javafx-maven-plugin</artifactId>
    <version>2.0</version>
</plugin>

<!-- ADD NEW PLUGIN -->
<plugin>
    <groupId>org.openjfx</groupId>
    <artifactId>javafx-maven-plugin</artifactId>
    <version>0.0.8</version>
    <configuration>
        <mainClass>de.unibw.inf2.fishification.Launch</mainClass>
    </configuration>
</plugin>
```

4. **Code Changes Required:**
   - Most JavaFX 2 code should work with JavaFX 21
   - Check deprecated APIs
   - Update CSS stylesheets if using JavaFX-specific properties

5. Build and test:
```bash
mvn clean javafx:run
```

---

## Phase 3: Framework Upgrades (4-6 weeks)

### Step 3.1: Migrate Jersey 1.x to 3.x

**Current:** Jersey 1.12
**Target:** Jersey 3.1.5

**IMPORTANT:** This is a major breaking change requiring significant code updates.

1. Update dependencies:
```xml
<!-- REMOVE OLD JERSEY 1.x -->
<dependency>
    <groupId>com.sun.jersey</groupId>
    <artifactId>jersey-core</artifactId>
    <version>1.12</version>
</dependency>

<!-- ADD JERSEY 3.x -->
<dependency>
    <groupId>org.glassfish.jersey.core</groupId>
    <artifactId>jersey-server</artifactId>
    <version>3.1.5</version>
</dependency>
```

2. **Package Rename - Global Search and Replace:**
```bash
# Find all Jersey imports
grep -r "import com.sun.jersey" src/

# Replace package names
com.sun.jersey.api       → org.glassfish.jersey.server
com.sun.jersey.spi       → org.glassfish.jersey.server.spi
com.sun.jersey.server    → org.glassfish.jersey.server
```

3. **JAX-RS API Updates:**
```java
// Imports change from javax to jakarta
// OLD:
import javax.ws.rs.GET;
import javax.ws.rs.Path;
import javax.ws.rs.Produces;
import javax.ws.rs.core.MediaType;

// NEW:
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
```

4. **Resource Configuration Changes:**
```java
// OLD (Jersey 1.x)
import com.sun.jersey.api.core.PackagesResourceConfig;
import com.sun.jersey.api.core.ResourceConfig;

ResourceConfig rc = new PackagesResourceConfig("com.example.resources");

// NEW (Jersey 3.x)
import org.glassfish.jersey.server.ResourceConfig;

ResourceConfig rc = new ResourceConfig()
    .packages("com.example.resources");
```

5. Update all JAX-RS resources:
```bash
find src/ -name "*.java" -exec sed -i 's/import javax.ws.rs/import jakarta.ws.rs/g' {} +
```

### Step 3.2: Update Jetty Server

**Current:** Jetty 7.6.2
**Target:** Jetty 11.0.19

1. Update dependencies:
```xml
<version.jetty>11.0.19</version.jetty>
```

2. **Code Changes Required:**
```java
// Server initialization is similar but some APIs changed
// OLD (Jetty 7):
Server server = new Server(8080);
ServletContextHandler context = new ServletContextHandler(ServletContextHandler.SESSIONS);
context.setContextPath("/");
server.setHandler(context);

// NEW (Jetty 11):
Server server = new Server(8080);
ServletContextHandler context = new ServletContextHandler(ServletContextHandler.SESSIONS);
context.setContextPath("/");
server.setHandler(context);
// Mostly compatible, but review deprecated methods
```

3. Update servlet API to Jakarta:
```xml
<dependency>
    <groupId>jakarta.servlet</groupId>
    <artifactId>jakarta.servlet-api</artifactId>
    <version>6.0.0</version>
</dependency>
```

4. Update imports:
```bash
find src/ -name "*.java" -exec sed -i 's/import javax.servlet/import jakarta.servlet/g' {} +
```

### Step 3.3: Update JUnit 4 to JUnit 5

1. Update dependencies:
```xml
<!-- REMOVE -->
<dependency>
    <groupId>junit</groupId>
    <artifactId>junit</artifactId>
    <version>4.10</version>
</dependency>

<!-- ADD -->
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-api</artifactId>
    <version>5.10.1</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter-engine</artifactId>
    <version>5.10.1</version>
    <scope>test</scope>
</dependency>
```

2. **Update Test Classes:**
```java
// OLD (JUnit 4)
import org.junit.Test;
import org.junit.Before;
import org.junit.After;
import org.junit.BeforeClass;
import org.junit.AfterClass;
import static org.junit.Assert.*;

public class MyTest {
    @BeforeClass
    public static void setUpClass() { }

    @Before
    public void setUp() { }

    @Test
    public void testSomething() {
        assertEquals(expected, actual);
    }
}

// NEW (JUnit 5)
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.AfterAll;
import static org.junit.jupiter.api.Assertions.*;

class MyTest {
    @BeforeAll
    static void setUpClass() { }

    @BeforeEach
    void setUp() { }

    @Test
    void testSomething() {
        assertEquals(expected, actual);
    }
}
```

3. Update Surefire plugin:
```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-surefire-plugin</artifactId>
    <version>3.2.5</version>
</plugin>
```

4. Automated migration tool:
```bash
# Use junit5-migration tool
git clone https://github.com/junit-team/junit5-migration-tool.git
# Or manually update test files
```

---

## Phase 4: Additional Updates (Optional - 2-3 weeks)

### Step 4.1: Replace JXL with Apache POI

**Current:** JXL 2.6.10 (unmaintained)
**Target:** Apache POI 5.2.5

1. Update dependencies:
```xml
<!-- REMOVE -->
<dependency>
    <groupId>net.sourceforge.jexcelapi</groupId>
    <artifactId>jxl</artifactId>
    <version>2.6.10</version>
</dependency>

<!-- ADD -->
<dependency>
    <groupId>org.apache.poi</groupId>
    <artifactId>poi</artifactId>
    <version>5.2.5</version>
</dependency>
<dependency>
    <groupId>org.apache.poi</groupId>
    <artifactId>poi-ooxml</artifactId>
    <version>5.2.5</version>
</dependency>
```

2. **Code Migration:**
```java
// OLD (JXL)
import jxl.*;
import jxl.write.*;

Workbook workbook = Workbook.getWorkbook(new File("file.xls"));
Sheet sheet = workbook.getSheet(0);
Cell cell = sheet.getCell(0, 0);
String value = cell.getContents();

// NEW (Apache POI)
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

Workbook workbook = WorkbookFactory.create(new File("file.xlsx"));
Sheet sheet = workbook.getSheetAt(0);
Row row = sheet.getRow(0);
Cell cell = row.getCell(0);
String value = cell.getStringCellValue();
```

### Step 4.2: Replace FindBugs with SpotBugs

1. Update plugin:
```xml
<!-- REMOVE -->
<plugin>
    <groupId>org.codehaus.mojo</groupId>
    <artifactId>findbugs-maven-plugin</artifactId>
    <version>2.5.2</version>
</plugin>

<!-- ADD -->
<plugin>
    <groupId>com.github.spotbugs</groupId>
    <artifactId>spotbugs-maven-plugin</artifactId>
    <version>4.8.3.0</version>
    <configuration>
        <xmlOutput>true</xmlOutput>
        <xmlOutputDirectory>target/spotbugs</xmlOutputDirectory>
    </configuration>
</plugin>
```

2. Run analysis:
```bash
mvn spotbugs:check
```

### Step 4.3: Update Other Dependencies

Update remaining dependencies as specified in `pom.xml.recommended`:
- Commons Configuration: 1.9 → 2.10.1
- Guice: 3.0 → 7.0.0
- EMF/Eclipse libraries to latest versions

---

## Testing Strategy

### Unit Tests
```bash
mvn clean test
```

### Integration Tests
```bash
mvn clean verify
```

### Security Scanning
```bash
mvn dependency-check:check
```

### Manual Testing Checklist
- [ ] Application starts without errors
- [ ] All features work as expected
- [ ] Logging outputs correctly
- [ ] REST APIs respond correctly
- [ ] Database connections work
- [ ] File I/O operations work
- [ ] UI renders properly (JavaFX)
- [ ] Performance is acceptable

---

## Rollback Plan

If issues occur during migration:

1. **Incremental Commits:** Each phase should be committed separately
2. **Git Revert:** Use `git revert` to undo specific commits
3. **Branch Strategy:** Keep main branch stable, test on feature branches
4. **Database Backups:** Ensure database backups before testing with updated code

---

## Android Migration (Separate Project)

The Android application requires a complete rewrite due to:
- Deprecated build system (Maven → Gradle)
- Outdated Android SDK (API 15 → API 34+)
- Deprecated libraries (ActionBarSherlock)

See `ANDROID_MIGRATION.md` for detailed Android migration guide.

---

## Support and Resources

- **Maven Central:** https://search.maven.org/
- **Log4j Documentation:** https://logging.apache.org/log4j/2.x/
- **Jackson Migration:** https://github.com/FasterXML/jackson/wiki/Jackson-Release-2.0
- **Jersey Migration:** https://eclipse-ee4j.github.io/jersey/
- **JavaFX Documentation:** https://openjfx.io/

---

## Conclusion

This migration is essential for:
- **Security:** Addressing critical vulnerabilities
- **Maintainability:** Using supported libraries
- **Performance:** Benefiting from modern optimizations
- **Compliance:** Meeting security audit requirements

Follow the phased approach to minimize risk and ensure each phase is thoroughly tested before proceeding to the next.
