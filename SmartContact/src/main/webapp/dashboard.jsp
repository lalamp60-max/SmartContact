<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%@ page import="java.util.List" %>

<%@ page import="java.util.Map" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.Contact" %>



<%!

    public String escapeHTML(String value) {

        if (value == null) return "";



        return value.replace("&", "&amp;")

                    .replace("<", "&lt;")

                    .replace(">", "&gt;")

                    .replace("\"", "&quot;")

                    .replace("'", "&#39;");

    }

    public String formatContactDate(long timestamp) {
        if (timestamp <= 0) return "Date unavailable";
        SimpleDateFormat formatter = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
        return formatter.format(new Date(timestamp));
    }

%>



<%

    List<Contact> contacts =

        (List<Contact>) request.getAttribute("contacts");



    Map<String, Integer> statistics =

        (Map<String, Integer>) request.getAttribute("statistics");



    String search = (String) request.getAttribute("search");

    String sort = (String) request.getAttribute("sort");

    String view = (String) request.getAttribute("view");

    String searchBy = request.getParameter("searchBy");
    String groupFilter = request.getParameter("group");
    String favoriteFilter = request.getParameter("favorite");

    if (searchBy == null || searchBy.trim().isEmpty()) searchBy = "all";
    if (groupFilter == null) groupFilter = "";
    if (favoriteFilter == null || favoriteFilter.trim().isEmpty()) favoriteFilter = "all";

    List<String> groups = (List<String>) request.getAttribute("groups");
    if (groups == null) {
        groups = new java.util.ArrayList<>();
        groups.add("Others");
        groups.add("Family");
        groups.add("Friends");
        groups.add("Work");
        groups.add("College");
    }




    List<Contact> recentlyAddedContacts =
        (List<Contact>) request.getAttribute("recentlyAddedContacts");
    List<Contact> recentlyUpdatedContacts =
        (List<Contact>) request.getAttribute("recentlyUpdatedContacts");

    if (recentlyAddedContacts == null)
        recentlyAddedContacts = new java.util.ArrayList<>();
    if (recentlyUpdatedContacts == null)
        recentlyUpdatedContacts = new java.util.ArrayList<>();

    if (contacts == null)

        contacts = new java.util.ArrayList<>();



    if (search == null) search = "";

    if (sort == null) sort = "";

    if (view == null) view = "all";



    int total = statistics == null ? 0 :

        statistics.getOrDefault("total", 0);



    int favorites = statistics == null ? 0 :

        statistics.getOrDefault("favorites", 0);



    int others = statistics == null ? 0 :

        statistics.getOrDefault("others", 0);



    String message = request.getParameter("message");

    String status = request.getParameter("status");



    String importedParam = request.getParameter("imported");

    String skippedParam = request.getParameter("skipped");

    String importError = request.getParameter("importError");



    String contextPath = request.getContextPath();



    String userName = (String) session.getAttribute("userName");



    if (userName == null || userName.trim().isEmpty()) {

        userName = "Smart User";

    }



    String dashboardActive = "all".equals(view) ? "active" : "";

    String favoritesActive = "favorites".equals(view) ? "active" : "";

%>



<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport" content="width=device-width, initial-scale=1.0">



    <title>Dashboard | Smart Contact Management</title>



    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">



    <style>

        * {

            box-sizing: border-box;

        }



        html {

            scroll-behavior: smooth;

        }



        body {

            margin: 0;

            font-family: Arial, sans-serif;

            background: #f4f7fc;

            color: #1e293b;

        }



        .dashboard-layout {

            display: flex;

            min-height: 100vh;

        }



        /* SIDEBAR */



        .sidebar {

            width: 255px;

            background: linear-gradient(180deg, #172554, #312e81, #4338ca);

            color: white;

            padding: 28px 18px;

            display: flex;

            flex-direction: column;

            flex-shrink: 0;

        }



        .brand {

            display: flex;

            align-items: center;

            gap: 12px;

            padding: 5px 10px 30px;

            border-bottom: 1px solid rgba(255,255,255,0.15);

        }



        .brand-icon {

            width: 43px;

            height: 43px;

            background: white;

            color: #4338ca;

            display: flex;

            align-items: center;

            justify-content: center;

            border-radius: 13px;

            font-size: 23px;

            flex-shrink: 0;

        }



        .brand h2 {

            font-size: 18px;

            margin: 0;

        }



        .brand small {

            color: #c7d2fe;

            font-size: 11px;

        }



        .menu-title {

            margin: 30px 12px 12px;

            color: #a5b4fc;

            font-size: 11px;

            font-weight: bold;

            letter-spacing: 1.5px;

        }



        .nav-links {

            display: flex;

            flex-direction: column;

            gap: 9px;

        }



        .nav-links a {

            color: #e0e7ff;

            text-decoration: none;

            padding: 13px 14px;

            border-radius: 10px;

            display: flex;

            align-items: center;

            gap: 13px;

            font-size: 14px;

            transition: 0.3s;

        }



        .nav-links a:hover,

        .nav-links a.active {

            background: rgba(255,255,255,0.17);

            color: white;

            transform: translateX(4px);

        }



        .sidebar-bottom {

            margin-top: auto;

            padding-top: 25px;

        }



        .logout-form button {

            width: 100%;

            border: none;

            background: rgba(255,255,255,0.13);

            color: white;

            padding: 13px;

            border-radius: 10px;

            cursor: pointer;

            text-align: left;

            font-size: 14px;

        }



        .logout-form button:hover {

            background: rgba(239,68,68,0.8);

        }



        /* MAIN CONTENT */



        .main-content {

            flex: 1;

            min-width: 0;

            padding: 30px;

        }



        .topbar {

            display: flex;

            align-items: center;

            justify-content: space-between;

            gap: 20px;

            margin-bottom: 28px;

        }



        .topbar h1 {

            margin: 0 0 7px;

            color: #172554;

            font-size: 27px;

        }



        .topbar p {

            margin: 0;

            color: #64748b;

            font-size: 14px;

        }



        .profile-badge {

            display: flex;

            align-items: center;

            gap: 10px;

            background: white;

            padding: 9px 15px;

            border-radius: 14px;

            box-shadow: 0 4px 15px rgba(15,23,42,0.05);

        }



        .profile-avatar {

            width: 38px;

            height: 38px;

            display: flex;

            align-items: center;

            justify-content: center;

            border-radius: 50%;

            background: linear-gradient(135deg,#6366f1,#8b5cf6);

            color: white;

            font-weight: bold;

        }



        .profile-badge strong {

            font-size: 13px;

        }



        .profile-badge small {

            display: block;

            color: #64748b;

            margin-top: 3px;

        }



        /* WELCOME BANNER */



        .welcome-banner {

            padding: 28px 30px;

            border-radius: 20px;

            color: white;

            background: linear-gradient(120deg,#4338ca,#6366f1,#8b5cf6);

            display: flex;

            align-items: center;

            justify-content: space-between;

            gap: 20px;

            margin-bottom: 25px;

            box-shadow: 0 12px 25px rgba(79,70,229,0.18);

        }



        .welcome-banner h2 {

            margin: 0 0 9px;

            font-size: 23px;

        }



        .welcome-banner p {

            margin: 0;

            color: #e0e7ff;

            font-size: 14px;

        }



        .welcome-emoji {

            font-size: 60px;

        }



        /* STATISTICS */



        .stats-grid {

            display: grid;

            grid-template-columns: repeat(3,1fr);

            gap: 20px;

            margin-bottom: 28px;

        }



        .stat-card {

            background: white;

            border-radius: 17px;

            padding: 23px;

            display: flex;

            align-items: center;

            gap: 17px;

            box-shadow: 0 5px 20px rgba(15,23,42,0.04);

            transition: 0.3s;

        }



        .stat-card:hover {

            transform: translateY(-5px);

        }



        .stat-icon {

            width: 55px;

            height: 55px;

            display: flex;

            align-items: center;

            justify-content: center;

            border-radius: 15px;

            font-size: 25px;

            flex-shrink: 0;

        }



        .purple { background: #ede9fe; }

        .pink { background: #fce7f3; }

        .blue { background: #dbeafe; }



        .stat-card h3 {

            margin: 0 0 7px;

            color: #64748b;

            font-size: 13px;

        }



        .stat-card strong {

            font-size: 27px;

            color: #172554;

        }



        /* CONTACT PANEL */



        .contacts-panel {

            background: white;

            border-radius: 18px;

            padding: 25px;

            box-shadow: 0 5px 20px rgba(15,23,42,0.04);

        }



        .panel-header {

            display: flex;

            justify-content: space-between;

            align-items: center;

            gap: 15px;

            margin-bottom: 22px;

        }



        .panel-header h2 {

            margin: 0;

            color: #172554;

            font-size: 19px;

        }



        .add-btn {

            background: linear-gradient(135deg,#4f46e5,#7c3aed);

            color: white;

            padding: 11px 17px;

            text-decoration: none;

            border-radius: 10px;

            font-weight: bold;

            font-size: 13px;

            white-space: nowrap;

            display: inline-block;

            transition: 0.3s;

        }



        .add-btn:hover {

            transform: translateY(-2px);

            box-shadow: 0 6px 15px rgba(79,70,229,0.25);

        }



        /* SEARCH, SORT AND EXPORT */



        .toolbar {

            display: flex;

            gap: 12px;

            margin-bottom: 20px;

            align-items: center;

        }



        .search-form {

            display: flex;

            flex: 1;

            gap: 9px;

        }



        .search-form input {

            flex: 1;

            min-width: 0;

            padding: 12px 14px;

            border: 1px solid #dbe3ef;

            border-radius: 10px;

            outline: none;

        }



        .search-form input:focus {

            border-color: #6366f1;

        }



        .search-form button,

        .sort-form select {

            border: none;

            border-radius: 10px;

            padding: 12px 15px;

            cursor: pointer;

            font-weight: bold;

        }



        .search-form button {

            background: #4f46e5;

            color: white;

        }



        .search-form button:hover {

            background: #3730a3;

        }



        .clear-btn {

            display: flex;

            align-items: center;

            text-decoration: none;

            background: #fee2e2;

            color: #b91c1c;

            padding: 10px 12px;

            border-radius: 10px;

            font-size: 13px;

        }



        .sort-form select {

            background: #eef2ff;

            color: #3730a3;

            border: 1px solid #e0e7ff;

        }



        .export-form {

            margin: 0;

        }



        .toolbar-btn {

            border: none;

            border-radius: 10px;

            padding: 12px 15px;

            cursor: pointer;

            font-size: 13px;

            font-weight: bold;

            white-space: nowrap;

        }



        .export-btn {

            background: #dcfce7;

            color: #166534;

            border: 1px solid #bbf7d0;

            transition: 0.3s;

        }



        .export-btn:hover {

            background: #bbf7d0;

            transform: translateY(-2px);

        }



        /* CONTACT TABLE */



        .table-wrapper {

            width: 100%;

            overflow-x: auto;

            border-radius: 12px;

        }



        .contacts-table {

            width: 100%;

            border-collapse: collapse;

            min-width: 1120px;

        }



        .contacts-table th {

            text-align: left;

            padding: 16px 12px;

            color: #64748b;

            font-size: 12px;

            background: #f8fafc;

            text-transform: uppercase;

            letter-spacing: 0.5px;

            white-space: nowrap;

        }



        .contacts-table td {

            padding: 16px 12px;

            border-bottom: 1px solid #eef2f7;

            font-size: 13px;

            vertical-align: middle;

        }



        .contacts-table tbody tr {

            transition: background 0.2s ease;

        }



        .contacts-table tbody tr:hover {

            background: #f8faff;

        }



        .contact-name {

            font-weight: bold;

            color: #1e293b;

        }



        .contact-avatar {

            display: inline-flex;

            width: 36px;

            height: 36px;

            align-items: center;

            justify-content: center;

            border-radius: 50%;

            margin-right: 9px;

            background: #ede9fe;

            color: #5b21b6;

            font-weight: bold;

            vertical-align: middle;

        }



        .favorite-star {

            color: #f59e0b;

            font-weight: bold;

        }



        /* ACTION BUTTONS */



        .contacts-table th:last-child {

            min-width: 390px;

        }



        .contacts-table td.actions-cell {

            min-width: 390px;

            padding: 14px 12px;

            white-space: nowrap;

        }



        .contact-actions {

            display: flex;

            align-items: center;

            justify-content: flex-start;

            flex-wrap: nowrap;

            gap: 9px;

            width: 100%;

        }



        .action-form {

            display: inline-flex;

            align-items: center;

            margin: 0;

            padding: 0;

        }



        .contact-actions .action-btn {

            min-width: 78px;

            height: 39px;

            padding: 0 11px;

            display: inline-flex;

            align-items: center;

            justify-content: center;

            gap: 6px;

            border: 1px solid transparent;

            border-radius: 9px;

            font-family: Arial, sans-serif;

            font-size: 12px;

            font-weight: 700;

            text-decoration: none;

            white-space: nowrap;

            cursor: pointer;

            transition: all 0.25s ease;

            box-sizing: border-box;

        }



        .contact-actions .action-icon {

            font-size: 15px;

            line-height: 1;

        }



        .contact-actions .view-btn {

            background: #e0f2fe;

            color: #0369a1;

            border-color: #bae6fd;

        }



        .contact-actions .view-btn:hover {

            background: #0284c7;

            color: white;

            transform: translateY(-3px);

        }



        .contact-actions .edit-btn {

            background: #ede9fe;

            color: #6d28d9;

            border-color: #ddd6fe;

        }



        .contact-actions .edit-btn:hover {

            background: #7c3aed;

            color: white;

            transform: translateY(-3px);

        }



        .contact-actions .favorite-btn {

            background: #fff7df;

            color: #a16207;

            border-color: #fde68a;

        }



        .contact-actions .favorite-btn:hover {

            background: #eab308;

            color: white;

            transform: translateY(-3px);

        }



        .contact-actions .favorite-btn.is-favorite {

            background: #fef3c7;

            color: #92400e;

            border-color: #fcd34d;

        }



        .contact-actions .favorite-btn.is-favorite:hover {

            background: #d97706;

            color: white;

        }



        .contact-actions .delete-btn {

            background: #fee2e2;

            color: #b91c1c;

            border-color: #fecaca;

        }



        .contact-actions .delete-btn:hover {

            background: #dc2626;

            color: white;

            transform: translateY(-3px);

        }



        .contact-actions .action-btn:active {

            transform: scale(0.95);

        }



        /* EMPTY STATE */



        .empty-state {

            text-align: center;

            padding: 55px 15px;

        }



        .empty-state .empty-icon {

            font-size: 55px;

            margin-bottom: 15px;

        }



        .empty-state h3 {

            color: #334155;

            margin-bottom: 8px;

        }



        .empty-state p {

            color: #64748b;

            margin-bottom: 20px;

        }



        /* MESSAGES */



        .success-message {

            background: #dcfce7;

            color: #166534;

            border: 1px solid #bbf7d0;

            padding: 13px 17px;

            border-radius: 10px;

            margin-bottom: 20px;

        }



        .error-message {

            background: #fee2e2;

            color: #991b1b;

            border: 1px solid #fecaca;

            padding: 13px 17px;

            border-radius: 10px;

            margin-bottom: 20px;

        }



        .no-results {

            text-align: center;

            color: #64748b;

            padding: 30px;

        }



        /* PROFESSIONAL CSV IMPORT SECTION */



        \#importCsvSection {

            scroll-margin-top: 25px;

        }



        .csv-import-card {

            margin-top: 25px;

            margin-bottom: 25px;

            padding: 26px;

            background: linear-gradient(135deg,#ffffff,#f8faff);

            border: 1px solid #e0e7ff;

            border-radius: 17px;

            box-shadow: 0 5px 20px rgba(15,23,42,0.04);

        }



        .csv-import-header {

            display: flex;

            align-items: center;

            gap: 14px;

            margin-bottom: 22px;

        }



        .csv-import-icon {

            width: 50px;

            height: 50px;

            display: flex;

            align-items: center;

            justify-content: center;

            border-radius: 13px;

            background: #ede9fe;

            font-size: 25px;

            flex-shrink: 0;

        }



        .csv-import-header h3 {

            margin: 0 0 6px;

            font-size: 19px;

            color: #172554;

        }



        .csv-import-header p {

            margin: 0;

            font-size: 13px;

            color: #64748b;

        }



        .csv-import-form {

            display: grid;

            grid-template-columns: 1fr 1fr;

            gap: 18px;

            align-items: end;

        }



        .csv-group-field label {

            display: block;

            margin-bottom: 9px;

            color: #334155;

            font-size: 13px;

            font-weight: 700;

        }



        .csv-group-field select {

            width: 100%;

            height: 46px;

            padding: 0 13px;

            border: 1px solid #dbe3ef;

            border-radius: 10px;

            background: white;

            color: #334155;

            font-size: 13px;

            outline: none;

            cursor: pointer;

        }



        .csv-group-field select:focus {

            border-color: #6366f1;

            box-shadow: 0 0 0 3px rgba(99,102,241,0.10);

        }



        .csv-upload-area {

            grid-column: 1 / -1;

            border: 2px dashed #c7d2fe;

            background: #f8faff;

            border-radius: 13px;

            padding: 30px 15px;

            text-align: center;

            transition: 0.3s;

            cursor: pointer;

        }



        .csv-upload-area:hover,

        .csv-upload-area.drag-active {

            background: #eef2ff;

            border-color: #6366f1;

        }



        .csv-upload-icon {

            font-size: 36px;

            margin-bottom: 10px;

        }



        .csv-upload-area h4 {

            margin: 0 0 7px;

            color: #334155;

            font-size: 15px;

        }



        .csv-upload-area p {

            margin: 0;

            color: #64748b;

            font-size: 12px;

        }



        .csv-browse-btn {

            display: inline-block;

            margin-top: 14px;

            padding: 10px 20px;

            border-radius: 8px;

            background: #eef2ff;

            color: #4338ca;

            font-size: 13px;

            font-weight: 700;

            cursor: pointer;

            transition: 0.3s;

        }



        .csv-browse-btn:hover {

            background: #e0e7ff;

        }



        .csv-selected-file {

            display: none;

            margin-top: 15px;

            padding: 11px 14px;

            background: #dcfce7;

            color: #166534;

            border-radius: 8px;

            font-size: 13px;

            font-weight: 600;

            word-break: break-word;

        }



        .csv-import-actions {

            grid-column: 1 / -1;

            display: flex;

            justify-content: flex-end;

        }



        .csv-import-btn {

            min-width: 190px;

            padding: 13px 22px;

            border: none;

            border-radius: 10px;

            background: linear-gradient(135deg,#4f46e5,#7c3aed);

            color: white;

            font-size: 14px;

            font-weight: 700;

            cursor: pointer;

            transition: 0.3s;

        }



        .csv-import-btn:hover:not(:disabled) {

            transform: translateY(-2px);

            box-shadow: 0 7px 16px rgba(79,70,229,0.22);

        }



        .csv-import-btn:disabled {

            opacity: 0.5;

            cursor: not-allowed;

            transform: none;

            box-shadow: none;

        }



        .import-result {

            margin-bottom: 20px;

            padding: 15px 18px;

            border-radius: 10px;

            font-size: 13px;

            font-weight: 600;

            line-height: 1.7;

        }



        .import-success {

            background: #dcfce7;

            color: #166534;

            border: 1px solid #bbf7d0;

        }



        .import-error {

            background: #fee2e2;

            color: #991b1b;

            border: 1px solid #fecaca;

        }



        /* RESPONSIVE DESIGN */



        @media(max-width: 1100px) {

            .toolbar {

                flex-wrap: wrap;

            }



            .search-form {

                flex-basis: 100%;

            }

        }



        @media(max-width: 950px) {

            .sidebar {

                width: 220px;

            }



            .main-content {

                padding: 22px;

            }



            .stats-grid {

                gap: 12px;

            }

        }



        @media(max-width: 700px) {

            .dashboard-layout {

                flex-direction: column;

            }



            .sidebar {

                width: 100%;

                padding: 16px;

            }



            .brand {

                padding-bottom: 15px;

            }



            .menu-title {

                margin-top: 18px;

            }



            .nav-links {

                display: grid;

                grid-template-columns: repeat(2,1fr);

            }



            .sidebar-bottom {

                margin-top: 15px;

            }



            .main-content {

                padding: 17px;

            }



            .stats-grid {

                grid-template-columns: 1fr;

            }



            .topbar {

                align-items: flex-start;

            }



            .profile-badge {

                display: none;

            }



            .welcome-banner {

                padding: 22px;

            }



            .welcome-emoji {

                font-size: 38px;

            }



            .toolbar {

                flex-direction: column;

                align-items: stretch;

            }



            .search-form {

                flex-direction: column;

            }



            .sort-form select,

            .export-form,

            .export-form button {

                width: 100%;

            }



            .panel-header {

                align-items: flex-start;

            }



            .csv-import-card {

                padding: 18px;

            }



            .csv-import-form {

                grid-template-columns: 1fr;

            }



            .csv-upload-area,

            .csv-import-actions {

                grid-column: 1;

            }



            .csv-import-actions {

                justify-content: stretch;

            }



            .csv-import-btn {

                width: 100%;

            }

        }



        @media(max-width: 450px) {

            .panel-header {

                flex-direction: column;

            }



            .add-btn {

                width: 100%;

                text-align: center;

            }



            .csv-import-header h3 {

                font-size: 16px;

            }

        }



        /* ==================================

   PHASE 2 - ADVANCED SEARCH

\================================== */



.advanced-search-panel {

    background: #ffffff;

    padding: 25px;

    margin-bottom: 24px;

    border-radius: 18px;

    border: 1px solid #e7eaf3;

    box-shadow: 0 8px 25px rgba(30, 64, 175, 0.06);

}



.advanced-search-heading {

    display: flex;

    justify-content: space-between;

    align-items: center;

    gap: 15px;

    margin-bottom: 22px;

}



.advanced-search-heading h2 {

    font-size: 20px;

    color: #172554;

    margin: 0 0 7px;

}



.advanced-search-heading p {

    color: #64748b;

    font-size: 13px;

    margin: 0;

}



.result-count {

    display: flex;

    flex-direction: column;

    align-items: center;

    background: #eef2ff;

    padding: 12px 20px;

    border-radius: 12px;

    min-width: 110px;

}



.result-count strong {

    color: #4338ca;

    font-size: 24px;

}



.result-count span {

    font-size: 11px;

    color: #64748b;

}



.advanced-search-form {

    display: grid;

    grid-template-columns: repeat(3, minmax(0, 1fr));

    gap: 18px;

}



.filter-field {

    display: flex;

    flex-direction: column;

    gap: 8px;

}



.filter-field label {

    font-size: 12px;

    font-weight: 700;

    color: #475569;

}



.filter-field input,

.filter-field select {

    width: 100%;

    min-width: 0;

    height: 44px;

    padding: 10px 12px;

    border: 1px solid #dbe3ef;

    border-radius: 9px;

    background: #ffffff;

    color: #1e293b;

    outline: none;

    font-size: 13px;

}



.filter-field input:focus,

.filter-field select:focus {

    border-color: #6366f1;

    box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);

}



.search-field {

    grid-column: span 2;

}



.filter-buttons {

    display: flex;

    align-items: flex-end;

    gap: 10px;

}



.apply-filter-btn,

.reset-filter-btn {

    height: 44px;

    padding: 0 18px;

    display: inline-flex;

    align-items: center;

    justify-content: center;

    border: none;

    border-radius: 9px;

    font-size: 13px;

    font-weight: 700;

    text-decoration: none;

    cursor: pointer;

    transition: 0.25s;

}



.apply-filter-btn {

    background: linear-gradient(135deg, #3157ee, #7042e8);

    color: white;

}



.apply-filter-btn:hover {

    transform: translateY(-2px);

    box-shadow: 0 6px 15px rgba(79, 70, 229, 0.2);

}



.reset-filter-btn {

    background: #fee2e2;

    color: #b91c1c;

}



.reset-filter-btn:hover {

    background: #fecaca;

}



@media(max-width: 900px) {



    .advanced-search-form {

        grid-template-columns: repeat(2, minmax(0, 1fr));

    }



    .search-field {

        grid-column: span 2;

    }

}



@media(max-width: 600px) {



    .advanced-search-panel {

        padding: 17px;

    }



    .advanced-search-heading {

        align-items: flex-start;

        flex-direction: column;

    }



    .advanced-search-form {

        grid-template-columns: 1fr;

    }



    .search-field {

        grid-column: span 1;

    }



    .filter-buttons {

        flex-direction: column;

        align-items: stretch;

    }



    .apply-filter-btn,

    .reset-filter-btn {

        width: 100%;

    }

}

    

        /* PHASE 6 - RECENTLY ADDED AND UPDATED CONTACTS */
        .recent-contacts-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 22px;
            margin-bottom: 28px;
        }
        .recent-panel {
            min-width: 0;
            background: #ffffff;
            padding: 23px;
            border-radius: 18px;
            box-shadow: 0 5px 20px rgba(15,23,42,0.04);
        }
        .recent-panel-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 18px;
        }
        .recent-panel-icon {
            width: 43px;
            height: 43px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 12px;
            background: #ede9fe;
            font-size: 21px;
            flex-shrink: 0;
        }
        .recent-panel-header h2 {
            margin: 0 0 5px;
            color: #172554;
            font-size: 17px;
        }
        .recent-panel-header p {
            margin: 0;
            color: #64748b;
            font-size: 12px;
        }
        .recent-contact-list {
            display: flex;
            flex-direction: column;
            gap: 11px;
        }
        .recent-contact-item {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
            padding: 12px;
            border: 1px solid #eef2f7;
            border-radius: 12px;
            transition: 0.25s;
        }
        .recent-contact-item:hover {
            background: #f8faff;
            border-color: #c7d2fe;
            transform: translateY(-2px);
        }
        .recent-contact-avatar {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            background: #ede9fe;
            color: #5b21b6;
            font-weight: bold;
            flex-shrink: 0;
        }
        .recent-contact-info { flex: 1; min-width: 0; }
        .recent-contact-info strong {
            display: block;
            color: #1e293b;
            font-size: 13px;
            margin-bottom: 5px;
            overflow-wrap: anywhere;
        }
        .recent-contact-info small {
            display: block;
            color: #64748b;
            font-size: 11px;
            overflow-wrap: anywhere;
        }
        .recent-contact-date {
            color: #64748b;
            font-size: 10px;
            text-align: right;
            flex-shrink: 0;
        }
        .recent-empty {
            padding: 25px 10px;
            text-align: center;
            color: #64748b;
            font-size: 13px;
        }
        .recent-view-link {
            display: inline-block;
            margin-top: 15px;
            color: #4f46e5;
            text-decoration: none;
            font-size: 12px;
            font-weight: bold;
        }
        .recent-view-link:hover { text-decoration: underline; }
        @media(max-width: 900px) {
            .recent-contacts-grid { grid-template-columns: 1fr; }
        }
        @media(max-width: 600px) {
            .recent-panel { padding: 17px; }
            .recent-contact-date { font-size: 9px; }
        }
        
        .success-message {
    background: #e7f8ed;
    color: #18743a;
    padding: 12px 16px;
    border-radius: 8px;
    margin-bottom: 15px;
}

.info-message {
    background: #eaf1ff;
    color: #3157ee;
    padding: 12px 16px;
    border-radius: 8px;
    margin-bottom: 15px;
}
/* DARK MODE TOGGLE BUTTON */

.topbar-right {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 15px;
    flex-wrap: wrap;
}

.theme-toggle {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    padding: 11px 16px;
    border: 1px solid #dbe3ef;
    border-radius: 12px;
    background: white;
    color: #334155;
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    white-space: nowrap;
    box-shadow: 0 4px 12px rgba(15, 23, 42, 0.05);
    transition: background-color 0.25s ease,
                color 0.25s ease,
                border-color 0.25s ease,
                transform 0.25s ease;
}

.theme-toggle:hover {
    transform: translateY(-2px);
    background: #eef2ff;
    border-color: #a5b4fc;
}

body.dark-mode .theme-toggle {
    background: #263449;
    color: #f8fafc;
    border-color: #475569;
}

body.dark-mode .theme-toggle:hover {
    background: #334155;
}

@media (max-width: 700px) {
    .topbar {
        flex-wrap: wrap;
    }

    .topbar-right {
        width: 100%;
        justify-content: space-between;
    }

    .theme-toggle {
        padding: 10px 13px;
    }
}

@media (max-width: 450px) {
    .topbar-right {
        justify-content: flex-start;
    }
}

/* =========================================
   SMART CONTACT - COMPLETE DARK MODE
========================================= */

body.dark-mode {
    background: #0f172a !important;
    color: #e2e8f0 !important;
}

/* Main Layout */
body.dark-mode .dashboard-layout,
body.dark-mode .main-content {
    background: #0f172a !important;
    color: #e2e8f0 !important;
}

/* Topbar */
body.dark-mode .topbar h1,
body.dark-mode .topbar p {
    color: #f1f5f9 !important;
}

body.dark-mode .profile-badge {
    background: #1e293b !important;
    color: #f8fafc !important;
    border: 1px solid #334155;
}

body.dark-mode .profile-badge strong,
body.dark-mode .profile-badge small {
    color: #e2e8f0 !important;
}

/* Statistics Cards */
body.dark-mode .stat-card,
body.dark-mode .contacts-panel,
body.dark-mode .recent-panel,
body.dark-mode .advanced-search-panel,
body.dark-mode .csv-import-card {
    background: #1e293b !important;
    color: #e2e8f0 !important;
    border: 1px solid #334155 !important;
    box-shadow: 0 5px 20px rgba(0,0,0,0.2);
}

/* Statistics */
body.dark-mode .stat-card h3,
body.dark-mode .stat-card strong {
    color: #f1f5f9 !important;
}

/* Panel Headings */
body.dark-mode .panel-header h2,
body.dark-mode .recent-panel-header h2,
body.dark-mode .advanced-search-heading h2,
body.dark-mode .csv-import-header h3 {
    color: #f8fafc !important;
}

body.dark-mode .recent-panel-header p,
body.dark-mode .advanced-search-heading p,
body.dark-mode .csv-import-header p {
    color: #cbd5e1 !important;
}

/* Recent Contacts */
body.dark-mode .recent-contact-item {
    background: #263449 !important;
    border-color: #475569 !important;
}

body.dark-mode .recent-contact-item:hover {
    background: #334155 !important;
}

body.dark-mode .recent-contact-info strong,
body.dark-mode .recent-contact-info small,
body.dark-mode .recent-contact-date,
body.dark-mode .recent-empty {
    color: #e2e8f0 !important;
}

/* Advanced Search */
body.dark-mode .filter-field label {
    color: #e2e8f0 !important;
}

body.dark-mode .result-count {
    background: #312e81 !important;
}

body.dark-mode .result-count strong {
    color: #c7d2fe !important;
}

body.dark-mode .result-count span {
    color: #e0e7ff !important;
}

/* Input Fields */
body.dark-mode input,
body.dark-mode select,
body.dark-mode textarea {
    background: #263449 !important;
    color: #f8fafc !important;
    border: 1px solid #475569 !important;
}

body.dark-mode input::placeholder,
body.dark-mode textarea::placeholder {
    color: #94a3b8 !important;
}

/* Contacts Table */
body.dark-mode .contacts-table {
    background: #1e293b !important;
}

body.dark-mode .contacts-table th {
    background: #334155 !important;
    color: #f8fafc !important;
}

body.dark-mode .contacts-table td {
    background: #1e293b !important;
    color: #e2e8f0 !important;
    border-color: #334155 !important;
}

body.dark-mode .contacts-table tbody tr:hover td {
    background: #263449 !important;
}

body.dark-mode .contact-name {
    color: #f8fafc !important;
}

/* CSV Import */
body.dark-mode .csv-import-card {
    background: #1e293b !important;
}

body.dark-mode .csv-upload-area {
    background: #263449 !important;
    border-color: #6366f1 !important;
}

body.dark-mode .csv-upload-area:hover,
body.dark-mode .csv-upload-area.drag-active {
    background: #312e81 !important;
}

body.dark-mode .csv-upload-area h4 {
    color: #f8fafc !important;
}

body.dark-mode .csv-upload-area p {
    color: #cbd5e1 !important;
}

body.dark-mode .csv-group-field label {
    color: #e2e8f0 !important;
}

/* Empty State */
body.dark-mode .empty-state h3,
body.dark-mode .empty-state p {
    color: #e2e8f0 !important;
}

body.dark-mode .no-results {
    color: #cbd5e1 !important;
}

/* Footer */
body.dark-mode footer {
    color: #94a3b8 !important;
}

/* Theme Button */
body.dark-mode .theme-toggle {
    background: #263449 !important;
    color: #f8fafc !important;
    border-color: #475569 !important;
}

body.dark-mode .theme-toggle:hover {
    background: #334155 !important;
}

/* Sidebar remains in its original gradient design */
body.dark-mode .sidebar {
    color: #ffffff !important;
}

/* Messages retain their status colors */
body.dark-mode .success-message,
body.dark-mode .import-success {
    background: #14532d !important;
    color: #dcfce7 !important;
    border-color: #166534 !important;
}

body.dark-mode .error-message,
body.dark-mode .import-error {
    background: #7f1d1d !important;
    color: #fee2e2 !important;
    border-color: #991b1b !important;
}

body.dark-mode .info-message {
    background: #1e3a8a !important;
    color: #dbeafe !important;
    border-color: #1d4ed8 !important;
}
    </style>

</head>



<body>



<div class="dashboard-layout">



    <!-- SIDEBAR -->



    <aside class="sidebar">



        <div class="brand">

            <div class="brand-icon">📇</div>



            <div>

                <h2>Smart Contacts</h2>

                <small>Management System</small>

            </div>

        </div>



        <div class="menu-title">MAIN MENU</div>



        <nav class="nav-links">



            <a href="<%= contextPath %>/dashboard"

               class="<%= dashboardActive %>">

                🏠 Dashboard

            </a>



            <a href="<%= contextPath %>/profile">
                👤 My Profile
            </a>

            <a href="<%= contextPath %>/favorites"

               class="<%= favoritesActive %>">

                ⭐ Favorites

            </a>



            <a href="<%= contextPath %>/groups">

                🗂️ Contact Groups

            </a>



            <a href="<%= contextPath %>/add-contact">

                ➕ Add Contact

            </a>



            <a href="#importCsvSection">

                📤 Import CSV

            </a>
            
            <a href="<%= request.getContextPath() %>/backup">
    <span>💾</span>
    <span>Download Backup</span>
</a>

<a href="<%= request.getContextPath() %>/restore">
    <span>♻️</span>
    <span>Restore Backup</span>
</a>



            <a href="<%= contextPath %>/index.jsp">

                🌐 Home

            </a>



        </nav>



        <div class="sidebar-bottom">



            <form action="<%= contextPath %>/logout"

                  method="post"

                  class="logout-form"

                  onsubmit="return confirm('Are you sure you want to exit?');">



                <button type="submit">

                    🚪 Exit Dashboard

                </button>



            </form>



        </div>



    </aside>



    <!-- MAIN CONTENT -->



    <main class="main-content">



        <!-- TOP BAR -->



        <header class="topbar">



            <div>

                <h1>Dashboard Overview</h1>

                <p>Manage all your contacts in one place.</p>

            </div>
            
            <button type="button" id="themeToggle" class="theme-toggle"
        aria-label="Switch to dark mode" title="Switch theme">
    🌙 <span>Dark Mode</span>
</button>



            <div class="profile-badge">



                <div class="profile-avatar">

                    <%= escapeHTML(userName.substring(0, 1).toUpperCase()) %>

                </div>



                <div>

                    <strong><%= escapeHTML(userName) %></strong>

                    <small>Contact Manager</small>

                </div>



            </div>



        </header>



        <!-- WELCOME BANNER -->



        <section class="welcome-banner">



            <div>

                <h2>

                    Welcome to Smart Contacts, <%= escapeHTML(userName) %>! 👋

                </h2>



                <p>

                    Organize, search and manage your contacts easily.

                </p>

            </div>



            <div class="welcome-emoji">📱</div>



        </section>



        <!-- SUCCESS AND ERROR MESSAGES -->



        <% if ("added".equals(message)) { %>



            <div class="success-message">

                ✅ Contact added successfully!

            </div>



        <% } else if ("updated".equals(message)) { %>



            <div class="success-message">

                ✅ Contact updated successfully!

            </div>



        <% } else if ("deleted".equals(message)) { %>



            <div class="success-message">

                🗑️ Contact deleted successfully!

            </div>



        <% } else if ("success".equals(status)) { %>



            <div class="success-message">

                ✅ Operation completed successfully!

            </div>



        <% } else if ("error".equals(status)) { %>



            <div class="error-message">

                ❌ Something went wrong. Please try again!

            </div>



        <% } %>
        
        <%
    String backupStatus = request.getParameter("status");

    if ("restore_success".equals(backupStatus)) {
%>
    <div class="success-message">
        Backup restored successfully! Your contacts and groups have been updated.
    </div>
<%
    } else if ("restore_cancelled".equals(backupStatus)) {
%>
    <div class="info-message">
        Backup restoration was cancelled.
    </div>
<%
    }
%>



        <!-- CSV IMPORT RESULT -->



        <% if (importedParam != null) { %>



            <div class="import-result import-success">

                ✅ CSV Import Completed!



                <br><br>



                Successfully Imported:

                <strong><%= escapeHTML(importedParam) %></strong>



                <br>



                Skipped Contacts:

                <strong><%= escapeHTML(skippedParam == null ? "0" : skippedParam) %></strong>

            </div>



        <% } else if ("noFile".equals(importError)) { %>
            <div class="import-result import-error">❌ Please select a CSV file before importing.</div>
        <% } else if ("invalidFile".equals(importError)) { %>
            <div class="import-result import-error">❌ Please upload a valid CSV file (maximum 5 MB).</div>
        <% } else if ("invalidHeaders".equals(importError)) { %>
            <div class="import-result import-error">❌ CSV headers must include Name and Phone Number. Other supported columns: Email, Address, Favorite, Group.</div>
        <% } else if ("emptyFile".equals(importError)) { %>
            <div class="import-result import-error">❌ The uploaded CSV file contains no data rows.</div>
        <% } else if ("sessionExpired".equals(importError)) { %>
            <div class="import-result import-error">❌ Your import preview expired. Please upload the CSV again.</div>
        <% } %>



        <!-- STATISTICS -->



        <section class="stats-grid">



            <div class="stat-card">



                <div class="stat-icon purple">👥</div>



                <div>

                    <h3>Total Contacts</h3>

                    <strong><%= total %></strong>

                </div>



            </div>



            <div class="stat-card">



                <div class="stat-icon pink">⭐</div>



                <div>

                    <h3>Favorite Contacts</h3>

                    <strong><%= favorites %></strong>

                </div>



            </div>



            <div class="stat-card">



                <div class="stat-icon blue">📋</div>



                <div>

                    <h3>Non-Favorite Contacts</h3>

                    <strong><%= others %></strong>

                </div>



            </div>



        </section>



        <!-- PHASE 6: RECENT CONTACTS -->
        <section class="recent-contacts-grid">

            <div class="recent-panel">
                <div class="recent-panel-header">
                    <div class="recent-panel-icon">🆕</div>
                    <div>
                        <h2>Recently Added</h2>
                        <p>Your latest added contacts</p>
                    </div>
                </div>
                <div class="recent-contact-list">
                    <% if (recentlyAddedContacts.isEmpty()) { %>
                        <div class="recent-empty">📭 No recently added contacts.</div>
                    <% } else { %>
                        <% for (Contact recentContact : recentlyAddedContacts) {
                            String recentName = recentContact.getName();
                            if (recentName == null || recentName.trim().isEmpty()) recentName = "Unknown";
                            String recentPhone = recentContact.getPhoneNumber() == null ? "" : recentContact.getPhoneNumber();
                        %>
                            <div class="recent-contact-item">
                                <div class="recent-contact-avatar"><%= escapeHTML(recentName.substring(0, 1).toUpperCase()) %></div>
                                <div class="recent-contact-info">
                                    <strong><%= escapeHTML(recentName) %></strong>
                                    <small>📞 <%= escapeHTML(recentPhone) %></small>
                                </div>
                                <div class="recent-contact-date"><%= escapeHTML(formatContactDate(recentContact.getCreatedAt())) %></div>
                            </div>
                        <% } %>
                    <% } %>
                </div>
                <a href="<%= contextPath %>/dashboard" class="recent-view-link">View All Contacts →</a>
            </div>

            <div class="recent-panel">
                <div class="recent-panel-header">
                    <div class="recent-panel-icon">🔄</div>
                    <div>
                        <h2>Recently Updated</h2>
                        <p>Your latest modified contacts</p>
                    </div>
                </div>
                <div class="recent-contact-list">
                    <% if (recentlyUpdatedContacts.isEmpty()) { %>
                        <div class="recent-empty">📭 No recently updated contacts.</div>
                    <% } else { %>
                        <% for (Contact recentContact : recentlyUpdatedContacts) {
                            String recentName = recentContact.getName();
                            if (recentName == null || recentName.trim().isEmpty()) recentName = "Unknown";
                            String recentPhone = recentContact.getPhoneNumber() == null ? "" : recentContact.getPhoneNumber();
                        %>
                            <div class="recent-contact-item">
                                <div class="recent-contact-avatar"><%= escapeHTML(recentName.substring(0, 1).toUpperCase()) %></div>
                                <div class="recent-contact-info">
                                    <strong><%= escapeHTML(recentName) %></strong>
                                    <small>📞 <%= escapeHTML(recentPhone) %></small>
                                </div>
                                <div class="recent-contact-date"><%= escapeHTML(formatContactDate(recentContact.getUpdatedAt())) %></div>
                            </div>
                        <% } %>
                    <% } %>
                </div>
                <a href="<%= contextPath %>/dashboard" class="recent-view-link">View All Contacts →</a>
            </div>

        </section>



        <!-- CONTACTS SECTION -->



        <section class="contacts-panel">



            <div class="panel-header">



                <h2>

                    <%= "favorites".equals(view)

                        ? "Favorite Contacts"

                        : "All Contacts" %>

                </h2>



                <a href="<%= contextPath %>/add-contact"

                   class="add-btn">

                    + Add New Contact

                </a>



            </div>



            <!-- SEARCH, SORT AND EXPORT -->



            <!-- PHASE 2: ADVANCED SEARCH, FILTERS AND SORTING -->
            <section class="advanced-search-panel">
                <div class="advanced-search-heading">
                    <div>
                        <h2>🔎 Advanced Search & Filters</h2>
                        <p>Search contacts by a specific field, combine filters and sort results.</p>
                    </div>
                    <div class="result-count">
                        <strong><%= contacts.size() %></strong>
                        <span>Results Found</span>
                    </div>
                </div>

                <form action="<%= contextPath %>/dashboard" method="get"
                      class="advanced-search-form">
                    <input type="hidden" name="view" value="<%= escapeHTML(view) %>">

                    <div class="filter-field search-field">
                        <label for="q">Search Contacts</label>
                        <input type="text" id="q" name="q"
                               placeholder="Enter name, phone, email, ID or address..."
                               value="<%= escapeHTML(search) %>">
                    </div>

                    <div class="filter-field">
                        <label for="searchBy">Search In</label>
                        <select id="searchBy" name="searchBy">
                            <option value="all" <%= "all".equals(searchBy) ? "selected" : "" %>>All Fields</option>
                            <option value="name" <%= "name".equals(searchBy) ? "selected" : "" %>>Contact Name</option>
                            <option value="phone" <%= "phone".equals(searchBy) ? "selected" : "" %>>Phone Number</option>
                            <option value="email" <%= "email".equals(searchBy) ? "selected" : "" %>>Email</option>
                            <option value="id" <%= "id".equals(searchBy) ? "selected" : "" %>>Contact ID</option>
                            <option value="address" <%= "address".equals(searchBy) ? "selected" : "" %>>Address</option>
                        </select>
                    </div>

                    <div class="filter-field">
                        <label for="group">Contact Group</label>
                        <select id="group" name="group">
                            <option value="">All Groups</option>
                            <% for (String groupName : groups) { %>
                                <option value="<%= escapeHTML(groupName) %>"
                                    <%= groupName.equals(groupFilter) ? "selected" : "" %>>
                                    <%= escapeHTML(groupName) %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <div class="filter-field">
                        <label for="favorite">Favorite Status</label>
                        <select id="favorite" name="favorite">
                            <option value="all" <%= "all".equals(favoriteFilter) ? "selected" : "" %>>All Contacts</option>
                            <option value="favorites" <%= "favorites".equals(favoriteFilter) ? "selected" : "" %>>Favorites Only</option>
                            <option value="nonfavorites" <%= "nonfavorites".equals(favoriteFilter) ? "selected" : "" %>>Non-Favorites Only</option>
                        </select>
                    </div>

                    <div class="filter-field">
                        <label for="sort">Sort By</label>
                        <select id="sort" name="sort">
                            <option value="" <%= "".equals(sort) ? "selected" : "" %>>Default Order</option>
                            <option value="az" <%= "az".equals(sort) ? "selected" : "" %>>Name A - Z</option>
                            <option value="za" <%= "za".equals(sort) ? "selected" : "" %>>Name Z - A</option>
                            <option value="phone" <%= "phone".equals(sort) ? "selected" : "" %>>Phone Number</option>
                            <option value="email" <%= "email".equals(sort) ? "selected" : "" %>>Email</option>
                            <option value="id" <%= "id".equals(sort) ? "selected" : "" %>>Contact ID</option>
                        </select>
                    </div>

                    <div class="filter-buttons">
                        <button type="submit" class="apply-filter-btn">🔍 Apply Filters</button>
                        <a href="<%= contextPath %>/dashboard?view=<%= java.net.URLEncoder.encode(view, "UTF-8") %>"
                           class="reset-filter-btn">↻ Clear All</a>
                    </div>
                </form>
            </section>

            <!-- EXISTING CSV EXPORT FEATURE -->
            <div class="toolbar">
                <form action="<%= contextPath %>/export-contacts" method="get" class="export-form">
                    <input type="hidden" name="q" value="<%= escapeHTML(search) %>">
                    <input type="hidden" name="searchBy" value="<%= escapeHTML(searchBy) %>">
                    <input type="hidden" name="view" value="<%= escapeHTML(view) %>">
                    <input type="hidden" name="sort" value="<%= escapeHTML(sort) %>">
                    <input type="hidden" name="group" value="<%= escapeHTML(groupFilter) %>">
                    <input type="hidden" name="favorite" value="<%= escapeHTML(favoriteFilter) %>">
                    <button type="submit" class="toolbar-btn export-btn">📥 Export Contacts</button>
                </form>
            </div>

            <!-- CONTACT LIST -->



            <% if (contacts.isEmpty()) { %>



                <div class="empty-state">



                    <div class="empty-icon">

                        <%= (search.isEmpty() && groupFilter.isEmpty() && "all".equals(favoriteFilter)) ? "📭" : "🔎" %>

                    </div>



                    <% if (!search.isEmpty() || !groupFilter.isEmpty() || !"all".equals(favoriteFilter)) { %>



                        <h3>No Matching Contacts Found</h3>



                        <p>

                            Try searching with another name,

                            phone number or email.

                        </p>



                        <a href="<%= contextPath %>/dashboard?view=<%= escapeHTML(view) %>"

                           class="add-btn">

                            Clear Search

                        </a>



                    <% } else { %>



                        <h3>No Contacts Available</h3>



                        <p>

                            Your contact list is empty.

                            Add your first contact now!

                        </p>



                        <a href="<%= contextPath %>/add-contact"

                           class="add-btn">

                            + Add First Contact

                        </a>



                    <% } %>



                </div>



            <% } else { %>



                <!-- CONTACT TABLE -->



                <div class="table-wrapper">



                    <table class="contacts-table">



                        <thead>

                            <tr>

                                <th>ID</th>

                                <th>Contact Name</th>

                                <th>Phone</th>

                                <th>Email</th>

                                <th>Favorite</th>

                                <th>Actions</th>

                            </tr>

                        </thead>



                        <tbody>



                        <% for (Contact contact : contacts) {



                            String contactName = contact.getName();



                            if (contactName == null ||

                                contactName.trim().isEmpty()) {

                                contactName = "Unknown";

                            }



                            String initial =

                                contactName.substring(0, 1).toUpperCase();



                        %>



                            <tr>



                                <!-- ID -->



                                <td>

                                    \#<%= contact.getContactId() %>

                                </td>



                                <!-- NAME -->



                                <td>



                                    <span class="contact-avatar">

                                        <%= escapeHTML(initial) %>

                                    </span>



                                    <span class="contact-name">

                                        <%= escapeHTML(contactName) %>

                                    </span>



                                </td>



                                <!-- PHONE -->



                                <td>

                                    <%= escapeHTML(contact.getPhoneNumber()) %>

                                </td>



                                <!-- EMAIL -->



                                <td>

                                    <%= escapeHTML(contact.getEmail()) %>

                                </td>



                                <!-- FAVORITE STATUS -->



                                <td>



                                    <% if (contact.isFavorite()) { %>



                                        <span class="favorite-star">

                                            ⭐ Yes

                                        </span>



                                    <% } else { %>



                                        No



                                    <% } %>



                                </td>



                                <!-- ACTION BUTTONS -->



                                <td class="actions-cell">



                                    <div class="contact-actions">



                                        <!-- VIEW -->



                                        <a href="<%= contextPath %>/contact-details?id=<%= contact.getContactId() %>"

                                           class="action-btn view-btn"

                                           title="View Contact">



                                            <span class="action-icon">👁</span>

                                            <span>View</span>



                                        </a>



                                        <!-- EDIT -->



                                        <a href="<%= contextPath %>/update-contact?id=<%= contact.getContactId() %>"

                                           class="action-btn edit-btn"

                                           title="Edit Contact">



                                            <span class="action-icon">✏️</span>

                                            <span>Edit</span>



                                        </a>



                                        <!-- FAVORITE -->



                                        <form action="<%= contextPath %>/favorite-contact"

                                              method="post"

                                              class="action-form">



                                            <input type="hidden"

                                                   name="id"

                                                   value="<%= contact.getContactId() %>">



                                            <input type="hidden"

                                                   name="action"

                                                   value="<%= contact.isFavorite()

                                                       ? "remove" : "add" %>">



                                            <button type="submit"

                                                    class="action-btn favorite-btn <%= contact.isFavorite() ? "is-favorite" : "" %>"

                                                    title="<%= contact.isFavorite()

                                                        ? "Remove from Favorites"

                                                        : "Add to Favorites" %>">



                                                <span class="action-icon">

                                                    <%= contact.isFavorite() ? "★" : "☆" %>

                                                </span>



                                                <span>

                                                    <%= contact.isFavorite()

                                                        ? "Favorited"

                                                        : "Favorite" %>

                                                </span>



                                            </button>



                                        </form>



                                        <!-- DELETE -->



                                        <form action="<%= contextPath %>/delete-contact"

                                              method="post"

                                              class="action-form"

                                              onsubmit="return confirm('Are you sure you want to delete this contact?');">



                                            <input type="hidden"

                                                   name="id"

                                                   value="<%= contact.getContactId() %>">



                                            <button type="submit"

                                                    class="action-btn delete-btn"

                                                    title="Delete Contact">



                                                <span class="action-icon">🗑</span>

                                                <span>Delete</span>



                                            </button>



                                        </form>



                                    </div>



                                </td>



                            </tr>



                        <% } %>



                        </tbody>



                    </table>



                </div>



            <% } %>



        </section>



        <!-- PROFESSIONAL CSV IMPORT CARD -->



        <section class="csv-import-card" id="importCsvSection">



            <div class="csv-import-header">



                <div class="csv-import-icon">

                    📤

                </div>



                <div>

                    <h3>Import Contacts from CSV</h3>



                    <p>

                        Upload your CSV file and easily add multiple contacts.

                    </p>

                </div>



            </div>



            <form action="<%= contextPath %>/import-contacts"

                  method="post"

                  enctype="multipart/form-data"

                  class="csv-import-form"

                  id="csvImportForm">



                <!-- DEFAULT GROUP -->



                <div class="csv-group-field">



                    <label for="defaultGroup">

                        🗂️ Select Default Contact Group

                    </label>



                    <select name="defaultGroup" id="defaultGroup">



                        <option value="Others">Others</option>

                        <option value="Family">Family</option>

                        <option value="Friends">Friends</option>

                        <option value="Work">Work</option>

                        <option value="College">College</option>



                    </select>



                </div>



                <div></div>



                <!-- UPLOAD AREA -->



                <div class="csv-upload-area" id="csvUploadArea">



                    <div class="csv-upload-icon">

                        📁

                    </div>



                    <h4>Drag & Drop Your CSV File Here</h4>



                    <p>

                        Or click below to browse files from your computer

                    </p>



                    <label for="csvFile" class="csv-browse-btn">

                        Browse CSV File

                    </label>



                    <input type="file"

                           id="csvFile"

                           name="csvFile"

                           accept=".csv,text/csv"

                           required

                           hidden>



                    <div class="csv-selected-file"

                         id="csvSelectedFile">

                    </div>



                </div>



                <!-- IMPORT BUTTON -->



                <div class="csv-import-actions">



                    <button type="submit"

                            class="csv-import-btn"

                            id="csvImportButton"

                            disabled>



                        📤 Import Contacts



                    </button>



                </div>



            </form>



        </section>



        <!-- FOOTER -->



        <footer style="text-align:center; padding:25px 10px; color:#64748b; font-size:13px;">



            © 2026 Smart Contact Management System.

            Built with Java, JSP, Servlets and DSA.



        </footer>



    </main>



</div>



<!-- JAVASCRIPT -->



<script>



    // Automatically hide normal success and error messages.



    const messages = document.querySelectorAll(

        ".success-message, .error-message"

    );



    messages.forEach(function(message) {



        setTimeout(function() {



            message.style.transition = "opacity 0.5s";

            message.style.opacity = "0";



            setTimeout(function() {

                message.remove();

            }, 500);



        }, 3000);



    });



</script>



<script src="<%= contextPath %>/js/script.js"></script>



<script>



    // CSV IMPORT ELEMENTS



    const csvFile = document.getElementById("csvFile");

    const csvUploadArea = document.getElementById("csvUploadArea");

    const csvSelectedFile = document.getElementById("csvSelectedFile");

    const csvImportButton = document.getElementById("csvImportButton");

    const csvImportForm = document.getElementById("csvImportForm");



    // Display selected file.



    function displaySelectedFile(file) {



        if (!file) return;



        if (!file.name.toLowerCase().endsWith(".csv")) {



            alert("Please select a valid CSV file.");



            csvFile.value = "";

            csvSelectedFile.style.display = "none";

            csvImportButton.disabled = true;



            return;

        }



        csvSelectedFile.style.display = "block";



        // textContent prevents filename HTML from being interpreted.



        csvSelectedFile.textContent =

            "✅ Selected File: " + file.name;



        csvImportButton.disabled = false;

        csvImportButton.textContent = "📤 Import Contacts";

    }



    // Browse File.



    csvFile.addEventListener("change", function() {



        if (this.files.length > 0) {

            displaySelectedFile(this.files[0]);

        }



    });



    // Clicking the upload area opens the file picker.



    csvUploadArea.addEventListener("click", function(event) {



        if (event.target.closest(".csv-browse-btn")) {

            return;

        }



        csvFile.click();



    });



    // Drag and Drop.



    csvUploadArea.addEventListener("dragover", function(event) {



        event.preventDefault();

        csvUploadArea.classList.add("drag-active");



    });



    csvUploadArea.addEventListener("dragleave", function(event) {



        if (!csvUploadArea.contains(event.relatedTarget)) {

            csvUploadArea.classList.remove("drag-active");

        }



    });



    csvUploadArea.addEventListener("drop", function(event) {



        event.preventDefault();



        csvUploadArea.classList.remove("drag-active");



        const files = event.dataTransfer.files;



        if (files.length > 0) {



            const file = files[0];



            try {



                const dataTransfer = new DataTransfer();



                dataTransfer.items.add(file);



                csvFile.files = dataTransfer.files;



                displaySelectedFile(file);



            } catch(error) {



                alert("Unable to select this file. Please use Browse CSV File.");



            }



        }



    });



    // Import Confirmation.



    csvImportForm.addEventListener("submit", function(event) {



        if (!csvFile.files.length) {



            event.preventDefault();



            alert("Please select a CSV file.");



            return;

        }



        if (!csvFile.files[0].name.toLowerCase().endsWith(".csv")) {



            event.preventDefault();



            alert("Please select a valid CSV file.");



            return;

        }



        csvImportButton.disabled = true;



        csvImportButton.textContent = "⏳ Importing Contacts...";



    });



</script>
<script>
document.addEventListener("DOMContentLoaded", function () {

    const themeToggle = document.getElementById("themeToggle");

    if (!themeToggle) return;

    function applyTheme(theme) {

        document.body.classList.toggle("dark-mode", theme === "dark");

        if (theme === "dark") {
            themeToggle.innerHTML = '☀️ <span>Light Mode</span>';
            themeToggle.setAttribute("aria-label", "Switch to light mode");
        } else {
            themeToggle.innerHTML = '🌙 <span>Dark Mode</span>';
            themeToggle.setAttribute("aria-label", "Switch to dark mode");
        }
    }

    const savedTheme = localStorage.getItem("smartContactTheme");

    applyTheme(savedTheme === "dark" ? "dark" : "light");

    themeToggle.addEventListener("click", function () {

        const isDark = document.body.classList.contains("dark-mode");

        const newTheme = isDark ? "light" : "dark";

        localStorage.setItem("smartContactTheme", newTheme);

        applyTheme(newTheme);

    });

});
</script>


</body>

</html>