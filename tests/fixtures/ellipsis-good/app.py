"""Docstring mentioning label = "Waiting..." is not UI."""
import logging
logger = logging.getLogger(__name__)

# set_label(_("Comment..."))  commented out
logger.info("Mounting the target...")
logger.debug(_("Retrying..."))
print("Starting...")
raise RuntimeError("Unable to continue...")
button.set_label(_("Search images…"))
