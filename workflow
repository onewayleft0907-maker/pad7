name: Extract Pad7 OS4 APKs
on: workflow_dispatch

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Install tools and extract
        run: |
          sudo apt-get update -qq && sudo apt-get install -y p7zip-full aria2 erofs-utils
          wget -qO dumper.tar.gz "https://github.com"
          tar -xzf dumper.tar.gz && chmod +x payload-dumper-go
          aria2c -x 16 -s 16 -k 1M -o uke_os4.zip "https://miui.com"
          ./payload-dumper-go -c 4 -p product,system_ext,system -o out uke_os4.zip
          mkdir -p APKs/product APKs/system_ext APKs/system mnt
          for part in product system_ext system; do
            sudo mount -t erofs -o ro out/${part}.img mnt || sudo mount -o loop,ro out/${part}.img mnt
            sudo find mnt -name "*.apk" -exec cp -n {} APKs/${part}/ \;
            sudo umount mnt
          done
          rm -f APKs/*/*framework* APKs/*/PackageInstaller.apk APKs/*/*Overlay*
      - name: Upload APKs
        uses: actions/upload-artifact@v4
        with:
          name: Pad7_OS4_All_APKs
          path: APKs/
