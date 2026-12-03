
#!/bin/bash

# ==========================================
# FLUTTER FEATURE-FIRST MIGRATION
# Safe to rerun - no overwrites
# ==========================================

if [ ! -f "pubspec.yaml" ]; then
    echo "ERROR: Run from Flutter project root."
    exit 1
fi

MOVED=0
SKIPPED=0
MISSING=0
CONFLICTS=0

move_file() {
    local src="lib/$1"
    local dest="lib/$2"

    # Same source and destination
    if [ "$src" = "$dest" ]; then
        echo "UNCHANGED: $1"
        SKIPPED=$((SKIPPED + 1))
        return
    fi

    # Source missing
    if [ ! -f "$src" ]; then
        if [ -f "$dest" ]; then
            echo "ALREADY MOVED: $2"
            SKIPPED=$((SKIPPED + 1))
        else
            echo "MISSING: $1"
            MISSING=$((MISSING + 1))
        fi
        return
    fi

    # Destination already exists
    if [ -e "$dest" ]; then
        echo "CONFLICT: $dest (source preserved)"
        CONFLICTS=$((CONFLICTS + 1))
        return
    fi

    mkdir -p "$(dirname "$dest")"
    mv "$src" "$dest"

    echo "MOVED: $1 -> $2"
    MOVED=$((MOVED + 1))
}

echo "Starting migration..."

# ==========================================
# AUTH
# ==========================================

move_file auth/auth_widgets.dart features/auth/widgets/auth_widgets.dart
move_file auth/check_email_screen.dart features/auth/screens/check_email_screen.dart
move_file auth/login_screen.dart features/auth/screens/login_screen.dart
move_file auth/register_company_screen.dart features/auth/screens/register_company_screen.dart
move_file auth/register_personal_screen.dart features/auth/screens/register_personal_screen.dart
move_file auth/register_type_screen.dart features/auth/screens/register_type_screen.dart
move_file auth/login_api_service.dart features/auth/services/login_api_service.dart
move_file service/auth_service.dart features/auth/services/auth_service.dart

# ==========================================
# CORE
# ==========================================

move_file core/apis/api.dart core/api/api.dart

move_file data/models/user_session_model.dart core/session/user_session_model.dart
move_file service/session_service.dart core/session/session_service.dart

move_file service/api_client.dart core/network/api_client.dart
move_file service/api_service.dart core/network/api_service.dart

move_file service/local_db_service.dart core/database/local_db_service.dart

move_file presentation/widgets/answer_view.dart core/widgets/answer_view.dart
move_file presentation/widgets/app_background.dart core/widgets/app_background.dart
move_file presentation/widgets/file_viewer.dart core/widgets/file_viewer.dart
move_file presentation/widgets/floating_nav_bar.dart core/widgets/floating_nav_bar.dart
move_file presentation/widgets/page_header.dart core/widgets/page_header.dart
move_file presentation/widgets/text_length_config.dart core/widgets/text_length_config.dart

# ==========================================
# HOME
# ==========================================

move_file presentation/home_entry.dart features/home/home_entry.dart
move_file presentation/home_shell.dart features/home/home_shell.dart

# ==========================================
# FORMS - MODELS
# ==========================================

move_file data/models/form_item_model.dart features/forms/models/form_item_model.dart
move_file data/models/form_list_item_model.dart features/forms/models/form_list_item_model.dart
move_file data/models/form_res_model.dart features/forms/models/form_res_model.dart
move_file data/models/form_visibility.dart features/forms/models/form_visibility.dart
move_file data/models/form_widget_model.dart features/forms/models/form_widget_model.dart
move_file data/models/image_info_model.dart features/forms/models/image_info_model.dart
move_file data/models/widget_model.dart features/forms/models/widget_model.dart

move_file data/repository/widget_id_generator.dart features/forms/repositories/widget_id_generator.dart

# ==========================================
# FORMS - BLOC
# ==========================================

move_file logic/bloc/form_builder/form_builder_bloc.dart features/forms/bloc/form_builder_bloc.dart
move_file logic/bloc/form_builder/form_builder_event.dart features/forms/bloc/form_builder_event.dart
move_file logic/bloc/form_builder/form_builder_state.dart features/forms/bloc/form_builder_state.dart

# ==========================================
# FORMS - SCREENS
# ==========================================

move_file presentation/screens/form_builder_screen.dart features/forms/screens/form_builder_screen.dart
move_file presentation/screens/form_filling_screen.dart features/forms/screens/form_filling_screen.dart
move_file presentation/screens/form_preview_screen.dart features/forms/screens/form_preview_screen.dart
move_file presentation/screens/my_forms_screen.dart features/forms/screens/my_forms_screen.dart

# ==========================================
# FORMS - BUILDER WIDGETS
# ==========================================

move_file presentation/widgets/draggable_widgets/draggable_address.dart features/forms/builder/widgets/draggable_address.dart
move_file presentation/widgets/draggable_widgets/draggable_checkbox_group.dart features/forms/builder/widgets/draggable_checkbox_group.dart
move_file presentation/widgets/draggable_widgets/draggable_date.dart features/forms/builder/widgets/draggable_date.dart
move_file presentation/widgets/draggable_widgets/draggable_dropdown.dart features/forms/builder/widgets/draggable_dropdown.dart
move_file presentation/widgets/draggable_widgets/draggable_matrix.dart features/forms/builder/widgets/draggable_matrix.dart
move_file presentation/widgets/draggable_widgets/draggable_mobile.dart features/forms/builder/widgets/draggable_mobile.dart
move_file presentation/widgets/draggable_widgets/draggable_textarea.dart features/forms/builder/widgets/draggable_textarea.dart

move_file presentation/widgets/draggable_widgets/shared/draggable_widget_style.dart features/forms/builder/shared/draggable_widget_style.dart

# ==========================================
# FORMS - BACKUP WIDGETS
# ==========================================

move_file presentation/widgets/draggable_widgets/backup/draggable_camera_capture.dart features/forms/builder/backup/draggable_camera_capture.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_checkbox.dart features/forms/builder/backup/draggable_checkbox.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_dropdown.dart features/forms/builder/backup/draggable_dropdown.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_file_picker.dart features/forms/builder/backup/draggable_file_picker.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_image_picker.dart features/forms/builder/backup/draggable_image_picker.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_number_field.dart features/forms/builder/backup/draggable_number_field.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_paragraph.dart features/forms/builder/backup/draggable_paragraph.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_radio_group.dart features/forms/builder/backup/draggable_radio_group.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_switch.dart features/forms/builder/backup/draggable_switch.dart
move_file presentation/widgets/draggable_widgets/backup/draggable_text_field.dart features/forms/builder/backup/draggable_text_field.dart

# ==========================================
# FORMS - OTHER BUILDER FILES
# ==========================================

move_file presentation/widgets/form_canvas.dart features/forms/builder/form_canvas.dart
move_file presentation/widgets/form_settings_sheet.dart features/forms/builder/form_settings_sheet.dart
move_file presentation/widgets/visibility_picker.dart features/forms/builder/form_visibility_picker.dart

# ==========================================
# FORMS - SERVICES
# ==========================================

move_file service/dynamic_form_widget_factory.dart features/forms/services/dynamic_form_widget_factory.dart
move_file service/form_repository.dart features/forms/services/form_repository.dart
move_file service/form_service.dart features/forms/services/form_service.dart

# ==========================================
# RESPONSES
# ==========================================

move_file data/models/response_model.dart features/responses/models/response_model.dart

move_file presentation/screens/my_submissions_screen.dart features/responses/screens/my_submissions_screen.dart
move_file presentation/screens/response_detail_screen.dart features/responses/screens/response_detail_screen.dart
move_file presentation/screens/response_edit_screen.dart features/responses/screens/response_edit_screen.dart
move_file presentation/screens/responses_screen.dart features/responses/screens/responses_screen.dart

move_file service/response_service.dart features/responses/services/response_service.dart

# ==========================================
# TEAM
# ==========================================

move_file presentation/screens/company_screen.dart features/team/screens/company_screen.dart
move_file presentation/screens/departments_screen.dart features/team/screens/departments_screen.dart
move_file presentation/screens/manage_screen.dart features/team/screens/manage_screen.dart
move_file presentation/screens/rights_screen.dart features/team/screens/rights_screen.dart
move_file presentation/screens/user_form_screen.dart features/team/screens/user_form_screen.dart
move_file presentation/screens/user_rights_screen.dart features/team/screens/user_rights_screen.dart
move_file presentation/screens/users_screen.dart features/team/screens/users_screen.dart

move_file presentation/widgets/department_picker.dart features/team/widgets/department_picker.dart

move_file service/company_service.dart features/team/services/company_service.dart
move_file service/department_service.dart features/team/services/department_service.dart
move_file service/rights_service.dart features/team/services/rights_service.dart
move_file service/user_service.dart features/team/services/user_service.dart

# ==========================================
# PROFILE
# ==========================================

move_file presentation/screens/profile_screen.dart features/profile/screens/profile_screen.dart

# ==========================================
# SPLASH
# ==========================================

move_file presentation/splash/get_started_screen.dart features/splash/get_started_screen.dart
move_file presentation/splash/splash_screen.dart features/splash/splash_screen.dart

# ==========================================
# SHARED WIDGETS
# ==========================================

move_file presentation/widgets/normal_widgets/custom_appbar.dart shared/widgets/custom_appbar.dart
move_file presentation/widgets/normal_widgets/custom_dragable_drawer.dart shared/widgets/custom_dragable_drawer.dart
move_file presentation/widgets/normal_widgets/hero_layout_widget.dart shared/widgets/hero_layout_widget.dart

# ==========================================
# EXISTING CORE FILES
# ==========================================

move_file core/constants/app_colors.dart core/constants/app_colors.dart
move_file core/constants/app_theme.dart core/constants/app_theme.dart
move_file core/utils/file_url.dart core/utils/file_url.dart
move_file core/utils/form_frequency.dart core/utils/form_frequency.dart
move_file core/utils/text_limits.dart core/utils/text_limits.dart
move_file core/utils/widget_id_generator.dart core/utils/widget_id_generator.dart

# ==========================================
# SUMMARY
# ==========================================

echo ""
echo "=========================================="
echo " MIGRATION SUMMARY"
echo "=========================================="
echo "Moved:       $MOVED"
echo "Skipped:     $SKIPPED"
echo "Missing:     $MISSING"
echo "Conflicts:   $CONFLICTS"
echo "=========================================="

echo ""
echo "Remaining files in old directories:"

for dir in auth data logic presentation service; do
    if [ -d "lib/$dir" ]; then
        find "lib/$dir" -type f
    fi
done

echo ""
echo "Migration script finished."

