# Naksha Demo

This demo shows how to use Naksha's storage abstraction layer with PostgreSQL (`here-naksha-lib-psql`). It uses Naksha `3.0.0-beta.59`, Kotlin `2.4.21`, and Gradle `9.7.0`.

## Set up the demo

Install a JDK (17 or later; 25 recommended) to launch the Gradle wrapper, and Docker to run the database. The build uses JDK 25 for the Gradle daemon and JDK 23 to compile and run the demo. Gradle detects local JDKs and can download missing toolchains. You don't need a separate Gradle installation.

```bash
git clone https://github.com/naksha-oss/demo.git
cd demo
```

While beta.59 is rolling out to Maven Central, Gradle looks for Naksha modules in Maven Local first (normally `~/.m2/repository`), then in Maven Central. Publish beta.59 to Maven Local from the Naksha checkout if you don't already have it. No Artifactory credentials are needed. Once beta.59 is on Central, set `nakshaUseMavenLocal=false` in `~/.gradle/gradle.properties` or pass `-PnakshaUseMavenLocal=false` to bypass local artifacts.

```bash
./gradlew assemble
```

On Windows, use `gradlew.bat` instead of `./gradlew`.

### IDEs (optional)

Open the directory containing `settings.gradle.kts` as a Gradle project. In IntelliJ IDEA or Android Studio, use the Gradle wrapper and delegate builds and runs to Gradle. In VS Code or Eclipse, import the project with Gradle support or run the wrapper from the IDE terminal. Kotlin editing and debugging support depends on the IDE and its Kotlin plugin. After updating an existing checkout, reload the Gradle project. If your IDE requires a Gradle JVM setting, choose JDK 25.

![File → Project from Existing Source](docs/open_1.png)
![Select the demo directory](docs/open_2.png)
![Import from external model → Gradle](docs/open_3.png)
![Trust the project](docs/open_4.png)

## Start PostgreSQL

Run the PostgreSQL 18 image used by Naksha, with the required PostGIS and PLV8 extensions. Use a fresh data directory; do not reuse the data directory from the PostgreSQL 16 demo. Port 5432 must be free on your machine.

```bash
mkdir -p "$HOME/demo/pg18_data"
docker run --name demo_pg18 \
  -v "$HOME/demo/pg18_data:/usr/local/pgsql/data" \
  -p 127.0.0.1:5432:5432 \
  -e PGUSER=postgres \
  -e PGDATABASE=postgres \
  -e PGPASSWORD=demopass \
  -d ghcr.io/naksha-oss/naksha-postgres:v18.6-rc1
```

Wait for PostgreSQL to finish initializing (`docker logs demo_pg18`). The database is `postgres` on `localhost:5432`, with user `postgres` and password `demopass`. These are local demo settings from [`storage.json`](src/main/resources/storage.json); scheduled `pg_cron` maintenance is disabled for this demo. You can stop and restart the database with `docker stop demo_pg18` and `docker start demo_pg18`.

## Run the examples

Start PostgreSQL first. In IntelliJ IDEA, open this README in the Markdown editor and click the **Run** triangle in the gutter next to the example you want to execute. If the triangle isn't shown, enable **Show gutter icons for running commands** in the Markdown settings, or paste that example into IntelliJ's Terminal from the `demo` directory.

Run **Initialize** first, then choose **Import features** or **Import features in parallel**. Once data is loaded, you can run the read and performance examples in any order.

To inspect the results in IntelliJ, open [`DEMO.sql`](DEMO.sql), attach it to the local PostgreSQL data source, and run the matching numbered statement under the caret. Run one statement at a time, not the whole file: the import examples are alternatives, and the cleanup check belongs after `clear`.

### Initialize the demo

Creates `demo_catalog` and its `demo_collection` collection with 12 partitions. Run this once before importing data.

```bash
./gradlew run --args=init
```

### Import features

Generates 2,000 random features with IDs `0` through `1999` and inserts them in one transaction. Each block of 1,000 features gets a group tag, starting at group `0`.

```bash
./gradlew run --args="import 2000"
```

### Import features in parallel

An alternative to the serial import. It splits writes by partition and runs them concurrently. Use an empty collection: both import commands generate the same IDs for a given count.

```bash
./gradlew run --args="import_parallel 2000"
```

### List all features

Reads the collection and prints the result count and each feature's tuple number, rather than its full JSON. After either import above, expect 2,000 results if no other writes have run.

```bash
./gradlew run --args=all_features
```

### Find features by group

Prints the IDs and feature numbers for features tagged with group `0` **or** group `1`. Pass one group number to query just that group.

```bash
./gradlew run --args="find_groups 0 1"
```

### Find features by HERE tile

Finds features whose reference point falls in the HERE tile containing the given **longitude, latitude, and tile level**, in that order. This example uses a level-10 tile near Berlin. The imported locations are random, so zero matches is normal.

```bash
./gradlew run --args="find_ref_quad 13.4 52.5 10"
```

### Run the parallel read and cache demo

Times a collection read and parallel feature loading through Naksha's cache, then prints the IDs ending in `0000`. It inserts one matching feature and repeats the read so you can see the new feature in the results. Each run adds a feature to the collection.

```bash
./gradlew run --args=performance_demo
```

### Clear the demo data

Deletes `demo_catalog` and its data. Run **Initialize** again before importing or querying.

```bash
./gradlew run --args=clear
```

See [`Main.kt`](src/main/kotlin/Main.kt) for the commands, [`ViewDemo.kt`](src/main/kotlin/ViewDemo.kt) for a layered read over two existing collections, and [`DEMO.sql`](DEMO.sql) for queries that inspect the stored data.

## Use Naksha in your own project

For Gradle, use this demo's [`settings.gradle.kts`](settings.gradle.kts), [`build.gradle.kts`](build.gradle.kts), and [`gradle/libs.versions.toml`](gradle/libs.versions.toml) as a reference. For Maven, declare the JVM publications (for example, `io.github.naksha-oss:here-naksha-lib-psql-jvm:3.0.0-beta.59`). Geo, JBON, and the storage model are now included in `here-naksha-lib-base`.

- [Naksha v3 source code](https://github.com/heremaps/naksha/tree/v3)
- [Naksha documentation](https://heremaps.github.io/naksha/)
- [Public Naksha releases on Maven Central](https://central.sonatype.com/search?q=naksha-oss)
- [Naksha PostgreSQL container images](https://github.com/users/naksha-oss/packages/container/package/naksha-postgres)
