# Contributing to Oracle DMS Replication

Thank you for your interest in contributing! This project helps organizations replicate Oracle databases to AWS S3 using DMS.

## How to Contribute

### Reporting Issues
- Use GitHub Issues to report bugs or request features
- Include Terraform version, AWS provider version, and error messages
- Provide minimal reproduction steps

### Pull Requests
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test with `terraform validate` and `terraform plan`
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Code Standards
- Follow Terraform best practices
- Include input validation for new variables
- Add security configurations where applicable
- Update documentation for any changes

### Testing
- Validate Terraform syntax: `terraform validate`
- Check formatting: `terraform fmt -check`
- Test with different Oracle versions and configurations

## Questions?
Open an issue for questions or discussions about the project.