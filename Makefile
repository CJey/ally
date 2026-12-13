APPNAME=ally
TARGET=./release/bin/${APPNAME}
MAINFILE=cmd/${APPNAME}/*.go

.PHONY: proto release
build:
	rm -f ${TARGET}
	MAINFILE=${MAINFILE} ./release/build ${APPNAME} ${TARGET}

env:
	@./release/build env

proto:
	cd proto && rm -f *.pb.go && ./protoc

clean:
	rm -rf bin *.rpm *.deb release/bin release/rpm/*.rpm release/dpkg/*.deb
	cd cmd/demo && rm -f atomic/atomic cache/cache httpd/httpd locker/locker

rpm:
	cd release/rpm && CGO_ENABLED=0 go run . && mv *.rpm ../../

rpm-amd64:
	cd release/rpm && CGO_ENABLED=0 go run . --arch amd64 && mv *.rpm ../../

rpm-arm64:
	cd release/rpm && CGO_ENABLED=0 go run . --arch arm64 && mv *.rpm ../../

deb:
	cd release/dpkg && CGO_ENABLED=0 go run . && mv *.deb ../../

deb-amd64:
	cd release/dpkg && CGO_ENABLED=0 go run . --arch amd64 && mv *.deb ../../

deb-arm64:
	cd release/dpkg && CGO_ENABLED=0 go run . --arch arm64 && mv *.deb ../../

amd64: deb-amd64 rpm-amd64
x64: amd64

arm64: deb-arm64 rpm-arm64

# 只留module行重新tidy，全部依赖升到最新；失败时还原go.mod
tidy:
	cp go.mod go.mod.bak && grep -m1 '^module ' go.mod.bak > go.mod && \
		if go mod tidy; then rm -f go.mod.bak; else mv go.mod.bak go.mod; exit 1; fi

vet:
	CGO_ENABLED=0 go fix ./...
	go fmt ./...
	CGO_ENABLED=0 go vet ./...
