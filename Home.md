# OUP Common Front-End Framework

sidebar test This repo contains the shared OUP front-end code built originally for "CES"
 and now being used as the foundation for "EPS" educational platform development
 across projects and divisions.

## Projects

OUP typically operates under a project model but this codebase deploys as a single
 platform. For this reason, project codes such as `ces`, `orb` and `gradebook` are
 used to distinguish features developed by different teams. These codes are
 also used for the branch names that build automatically to test servers for
 sprint testing.

## Feature branches

When a developer on the "ces" project creates a feature branch,
 this should be in the format:

    feature/ces/{feature-name}

For example:

    feature/ces/pupil-bookshelf

Teams should follow Git Flow conventions where possible.

This uses the notion of "folders" created by using `/` characters in
 branch names. Many Git tools such as
 SourceTree create virtual folders in their UIs when this convention,
 making branch management clearer.

##  Continuous Integration

The shared `develop` branch will automatically test and build.


### Merging into develop

Pull requests are required when merging changes into `develop`.
