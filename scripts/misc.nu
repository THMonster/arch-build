#!/usr/bin/env nu

def download_pkgbuild [pkgname: string] {
	# git clone https://git.archlinux.org/svntogit/packages.git --single-branch -b packages/${PKGNAME}
	# mv ./packages/repos/extra-x86_64/* ./
	# rm ./packages -rf
	paru -G $pkgname
	glob ('./' + $pkgname + '/*') | each { |x|
		mv $x ./
	}
	rm $pkgname -rf
}

def check_version [pkgname: string, plist: table<name: string, version: string>, is_git: bool = false] {
    if $is_git {
        makepkg --nobuild -d
    }

    let src_info = makepkg --printsrcinfo | parse -r '(?<k>\S+)\s+=\s+(?<v>.+)'
    print $src_info

    mut epoch = ''
    mut pkgver = 'a'
    mut pkgrel = '1'

    for $kv in $src_info {
        match ($kv | get k) {
            "epoch" => { $epoch = $kv | get v }
            "pkgver" => { $pkgver = $kv | get v }
            "pkgrel" => { $pkgrel = $kv | get v }
            _ => {}
            }
    }
    
    let final_ver = if ($epoch | is-empty) {
        $pkgver + '-' + $pkgrel
    } else {
        $epoch + ':' + $pkgver + '-' + $pkgrel
    }
	print ('new version: ' + $final_ver)

    let old_ver =  $plist | where name == $pkgname | get -o 0.version | default 'a'
	print ('old version: ' + $old_ver)
    
    let cmp = vercmp $final_ver $old_ver | into int
    if $cmp <= 0 { 
        return false
    } else {
        return true
    }
}
