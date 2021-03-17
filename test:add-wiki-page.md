# Intro

The sidebar of the wiki is created automatically using [Github Wiki Sidebar](https://github.com/adriantanasa/github-wiki-sidebar), please take a moment to read through the documentation there.  Everything here is built using the default options.

# Naming files

 Each file is namespaced according to the section in the sidebar it lives in.  For example `projects:ELT-Hub.md` is built by Github Wiki Sidebar into the `Projects` section of the sidebar.

## End-to-End Scenario
**Configure the job**
* clone locally your wiki repository
* execute the job in default mode (optionally with git push _--git-push_)

**Updating sidebar menu**

* if there is no need to update the options for the job - run in _--silent_ mode (recommended for automation - integration with GitHub hooks
* when updates are needed - execute the job with the default parameters (_--enquire_) mode - hit <ENTER> to leave the previously changed options unchanged.

Example for a public wiki:

```shell
git clone https://github.com/adriantanasa/github-wiki-sidebar.wiki.git
cd github-wiki-sidebar.wiki
github-wiki-sidebar --git-push
```

```shell
# updating the sidebar menu
github-wiki-sidebar --silent --git-push
```

[![Generate custom GitHub wiki sidebar with order and custom template - asciicast](https://asciinema.org/a/vhcfzXYJclbJqRI2zU1exDQwh.png)](https://asciinema.org/a/vhcfzXYJclbJqRI2zU1exDQwh)