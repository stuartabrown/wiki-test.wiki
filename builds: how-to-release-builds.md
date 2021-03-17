# EPS Releases & Build Deployment

## Steps involved:
- Taking the release cut from develop
- Deploying to TEST
- Deploying to UAT
- Deploying to PREPROD
- Making master ready for production deployment
- Generating the release report
- Cherry picking to Release branch

### Taking the release cut from develop
- Pull the latest code into develop branch.
- Create a sub branch with pattern `release/<year>/<PlanningQuarter>.<sprint>.<version>`
    Example:
    -   git checkout –b release/2020/11.1.3
    -	git push –u origin release/2020/11.1.3
    -	Now keep the reference of the commit hash where the release branch is.

### Deploying to TEST
- Checkout the branch “pipeline/test”.
- Run the below commands in the git terminal.
    git reset --hard `<commit hash>`
    git push --force origin pipeline/test
- Ensure the AWS Test CodePipeline triggered to build.

### Deploying to UAT
- Checkout the branch “pipeline/uat”.
- Run the below commands in the git terminal.
	git reset --hard `<commit hash>`
	git push --force origin pipeline/uat
- Ensure the AWS UAT CodePipeline triggered to build.
- The AWS UAT CodePipeline has one manual authorization step. Complete authorization for deployment.

### Deploying to PREPROD
- Checkout the branch “pipeline/preprod”.
- Run the below commands in the git terminal.
	git reset --hard `<commit hash>`
	git push --force origin pipeline/preprod
- Ensure the AWS PREPROD CodePipeline triggered to build.
- The AWS PREPROD CodePipeline has two manual authorization step. Complete authorization steps for deployment.

### Making master ready for production deployment
- The day before the production deployment, create a PR to merge the release branch to master and add the TCs for review.
- Merge the branch once the PR is approved.
- If there are any conflicts during the merge, make sure the conflicts are resolved carefully and merge the branch.
- Ensure the AWS PROD CodePipeline is triggered for deployment. The PROD CodePipeline has three manual steps. These Manual steps will be authorized by the CirrusHQ team on the day of deployment.


### Generating the release report
When you are doing this for the first time in your git bash. Please follow below steps to generate the alias command.

git config --global alias.reportsave '!f() { git logline release/2020/$1..release/2020/$2 | Grep "Merge pull" > release_report_$2.txt; }; f'


Run the below command in the git bash.
git reportsave `<Prod version> <Release version>`

Example:
git reportsave 11.1.0 11.2.0

The release report will be generated in the root folder with appropriate release version.

### Cherry picking to Release branch
After the TEST/UAT/PREPROD deployments, in some cases the build needs a fix. We have to cherry pick the PR fix into the release branch. In case of merging multiple PRs, cherry pick the PRs in the ascending order of the PR numbers one by one into the release branch.
After the merge is successful, repeat the above procedures to complete the deployments to TEST, UAT & PREPROD environments.
