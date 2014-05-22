# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Misc

      def remind
        sep = ?= * 100
        puts <<-EOS.gsub(/^\s+\|/, '')
          |#{ sep.black }
          |QUICK function active
          |TIMER function active
          |TAB completion active
          |IRB {ruby_script} runs the script
          |#{ sep.black }
          |Clipboard:
          |  COPY, PASTE, EP - evaluate paste
          |#{ sep.black }
          |Commands inside IRB:
          |  (HELP Classname, string or symbol), EXIT, QUIT, CONF - show IRB configuration
          |  IRB ClassName - new subsession, where self is then that class
          |  JOBS - lists subsessions, FG ssn - switch to a subsession, KILL ssn
          |  SOURCE filename - load and execute given file
          |  BINDINGS - list current bindings, IRB_CWWS - print current binding
          |#{ sep.black }
          |IRB extensions:
          |  interesting_methods
          |  local_methods
          |  RI - Array.ri OR Array.ri :pop OR arr.ri :pop
          |  looksee e.g. lp [] (if it loads)
          |#{ sep.black }
        EOS
      end

    end
  end
end
