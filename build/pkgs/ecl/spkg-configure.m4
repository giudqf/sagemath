SAGE_SPKG_CONFIGURE([ecl], [

  # Default to installing the SPKG
  sage_spkg_install_ecl=yes

  SAGE_SPKG_DEPCHECK([gcc gc gmp], [
    AC_PATH_PROG([ECL_CONFIG], [ecl-config])
    AS_IF([test x$ECL_CONFIG != x], [
      # "CPPFLAGS" is not a typo, the --cflags output from
      # ecl-config typically contains -D and -I flags.
      saved_CPPFLAGS="${CPPFLAGS}"
      CPPFLAGS="${CPPFLAGS} $($ECL_CONFIG --cflags)"

      AC_LANG_PUSH([C])
      AC_RUN_IFELSE([AC_LANG_PROGRAM([[
        #include <ecl/config.h>
      ]],[[
        if (ECL_VERSION_NUMBER < 240510) { return 1; }
      ]])],
      [
        sage_spkg_install_ecl=no
      ],
      [
        CPPFLAGS="${saved_CPPFLAGS}"
        AC_MSG_NOTICE([ecl found but too old])
      ])
      AC_LANG_POP([C])

      # ECL 26.3.27+ allocates the main thread environment as a static
      # struct first_env in src/c/main.d. ECL_USE_MPROTECT calls
      # mprotect() on this struct for fast interrupt dispatch, which
      # requires a page-aligned address. If the static variable is not
      # aligned, ecl crashes with "Unable to mprotect environment" when
      # signals arrive while interrupts are disabled (e.g. in ecl_cons).
      # See https://github.com/sagemath/sage/pull/41879.
      # Older ECL versions allocated this via mmap (always aligned) and
      # do not have the symbol; accept those. For newer versions, look
      # up the symbol via nm and verify it is page-aligned.
      AS_IF([test x$sage_spkg_install_ecl = xno], [
        AC_MSG_CHECKING([whether ecl first_env is page-aligned])
        ecl_libdir=`$ECL_CONFIG --libdir 2>/dev/null`
        ecl_bindir=`$ECL_CONFIG --bindir 2>/dev/null`
        ecl_first_env_addr=""
        for ecl_check_file in \
              "$ecl_libdir"/libecl.so* \
              "$ecl_libdir"/libecl.dylib \
              "$ecl_libdir"/libecl.a \
              "$ecl_bindir"/ecl; do
          test -f "$ecl_check_file" || continue
          ecl_first_env_addr=`nm -a "$ecl_check_file" 2>/dev/null | \
            $AWK '$NF == "first_env" { print $1; exit }'`
          AS_IF([test -n "$ecl_first_env_addr"], [break])
        done
        AS_IF([test -z "$ecl_first_env_addr"], [
          AC_MSG_RESULT([first_env symbol not found, assuming old ecl implementation])
        ], [
          ecl_pagesize=`getconf PAGESIZE 2>/dev/null`
          AS_IF([test -z "$ecl_pagesize"], [ecl_pagesize=4096])
          ecl_first_env_dec=`printf '%d' "0x$ecl_first_env_addr" 2>/dev/null`
          AS_IF([test -n "$ecl_first_env_dec" && \
                 test `expr "$ecl_first_env_dec" % "$ecl_pagesize"` -eq 0], [
            AC_MSG_RESULT([yes (0x$ecl_first_env_addr, page size $ecl_pagesize)])
          ], [
            AC_MSG_RESULT([no (0x$ecl_first_env_addr, page size $ecl_pagesize)])
            AC_MSG_NOTICE([ecl first_env is not page-aligned; will crash with mprotect])
            CPPFLAGS="${saved_CPPFLAGS}"
            sage_spkg_install_ecl=yes
          ])
        ])
      ])
    ])
  ])
],[],[],[
  # post-check
  if test x$sage_spkg_install_ecl = xyes; then
    AC_SUBST(SAGE_ECL_CONFIG, ['${prefix}'/bin/ecl-config])
  else
    AC_SUBST(SAGE_ECL_CONFIG, [$ECL_CONFIG])
  fi

  # Kenzo cannot yet be provided by the system, so we always use
  # the SAGE_LOCAL path for now.
  AC_SUBST(SAGE_KENZO_FAS, ['${prefix}'/lib/ecl/kenzo.fas])
])
